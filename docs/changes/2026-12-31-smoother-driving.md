- Driving is smoother: the city's background work no longer lands in the same moment.

## Backlog
- found: police, story and street record timers still share a frame with main.gd's story tick now and then (main.gd is another lane)
- found: jobs.gd, rides.gd and the minimap's drawing each cost 0.15 to 0.7 ms of every frame

## Decisions
- ADR-0055

## Evidence

Old and new replay the same 7,201 frames (Marszałkowska, Behind, High, seed 17, headless, cloud).
Each frame takes the fastest of three runs, so other load on the machine drops out.

| | median ms | p95 ms | p99 ms | frames over 1.5 x median |
|---|---|---|---|---|
| old | 6.90 | 9.35 | 11.74 | 2.6 % |
| timers take turns | 7.03 | 9.01 | 10.78 | 1.1 % |
| old (second set) | 7.09 | 9.36 | 11.87 | 2.3 % |
| city loader only | 6.69 | 9.17 | 11.77 | 3.1 % |
| both | 6.82 | 8.78 | 10.81 | 1.4 % |

- Crowds keep their places and sizes. A full update still happens at setup, on a refresh and after a map jump.
- Police and the first ten minutes carry a late step's remainder, so the number of steps is the same. Street record samples and race finishes keep their own clocks.
- The city loader keeps its ordered list of sectors while the car, the focus and the view stay inside the same bounds. Jumps, expected shots and view switches still scan all sectors. `check_streaming.gd -- --only=oracle` compares both scans on one synthetic drive.
