- Racers and trams take turns at crossings. Drivers on bridges ignore traffic below, and drivers on ramps account for cars ahead when braking or passing.
- Ambulances warn and respond to drivers on their road level. Blocking one counts only while you keep driving in its way with room to pull aside, including in tunnels.
- Crash scenes wait for the driving guide to finish. A night-meet raid brings the police back into pursuit while they’re searching for you.

## Backlog
- fixed: N01, crash scenes respect startup flags and wait when a chase, race or the active guide needs the street
- fixed: F03, ambulance encounters require the same road level for warnings, blocking and rewards for giving way
- fixed: CH-01, trams have crossing priority until a road car is already in their swept path, and off-camera trams hide their unposed bodies while continuing to move
- fixed: CH-06, braking and passing check the road height at the player’s position on ramps
- found: CH-07, unusable map-edge exits need blocked-road routing, recovery across retargets and progress measured from the recovery path (plan C6/C7)
- fixed: CH-09, pull-over time resets when the chaser loses sight or the chase changes phase
- fixed: R10, a night-meet raid supersedes the officer stop or resumes a chase from SEARCH
- found: CH-01f/CH-01g, at angled tram crossings (45-70 degrees) a car can still be given way into a tram or skip braking by the alignment exemption; also on main before this PR (plan C7, shared clearance)

## Decisions
- none: bug fixes inside existing owners; the road-level gap (lane_graph ROAD_LEVEL_GAP, 3 m, the value traffic's BODY_LEVEL_GAP already used) and the tram right-of-way rule are shared between traffic.gd and trams.gd rather than new patterns; the chase stack itself stays ADR-0039's work
