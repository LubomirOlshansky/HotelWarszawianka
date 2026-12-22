- You may pass a small bumper-to-bumper bump on an avenue. Drivers signal around it while the people involved stand on the pavement.

## Backlog

- fixed: A long-route delivery used up its promise before the player could see it, even when a reroute bypassed the van.
- fixed: Tow trucks and delivery vans could resume lane following while the player or another car occupied their departure corridor.
- found: In heavy traffic, over 191 bench races, racers' head-ons were 44 against 29 before the living traffic and their overlaps 115 against 90. One seed set per side; re-run the heavy rows on a second seed set before calling it a rise.
- found: A town car changing lane touched the player's path once in 12 five-minute street drives (Aleje, Normal, seed 17). 14 more Aleje Normal drives did not repeat it; the cause is not known.
- found: The avenue census measured 3 of 8 blocked-lane approaches completing the bypass, below the 80% gate.

## Roadmap

- ticked: "E1b: small crashes and traffic reacting to them"

## Decisions

- ADR-0047
- ADR-0050

## Evidence

Minor collisions use the existing CAR and SCENE slots. The scene checker reads the car instance
alpha and samples the existing draw-call monitor before and during placement. The original
lateral-move reservation owns signalling, gap acceptance, the bypass and any return.

The headless fixture held the draw counter at 0 → 0 and verified both cars' hazard bits. The
rendered counter and close-ups remain for the live-city run. Three interleaved 90-second stands
against branch head held median mean traffic and body time at 0.631 ms and moved median p95 from
0.774 to 0.764 ms. All 44 race-bench outcomes matched branch head.

Across twelve 300-second geometry-only headless runs, Busy and Normal traffic on Aleje
Jerozolimskie and Marszałkowska at seeds 17, 43 and 71 exposed 13 of 13 placed scenes. The average
was 1.08 encounters per five minutes, including two exposed minor collisions and two long-leg
deliveries across the matrix. The shortest gap between exposed major road incidents was 153.4 s.
All four safety counters were zero. The census recorded no voluntary glances or parked vehicle
releases. The glance fixture reached a minimum 91.4% of desired pace. The departure fixture
held both vehicles for the signal, the occupied lane and the stationary and approaching player.
