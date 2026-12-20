- Meet running clubs warming up and cycling packs slipping into single file on your drive through Warsaw.

## Backlog
- fixed: Scheduled club loops rarely put runners or cyclists in view during a short drive.

## Roadmap
- added: "E1a roadside running club and cycling pack encounters"

## Evidence

The crossing extension waits for shared crossing protection in traffic. This change uses existing footways and cycle paths for the performances.

The five-minute census is `tools/street_sample.sh --clubs --hours=12:55,13:15`. It uses the street exposure owner's safe-area and road-level checks, the pack owner's action identity, and the existing draw-call counter.

A headless lane-graph replay found a readable club in 12 of 12 five-minute drives at those hours and both kinds in 8. At 11:15 the three routes added six preparation-window drives. Across all 18 drives, 18 found a club, 10 found both and no named club repeated within two minutes. The largest paired pack CPU increases were 0.0087 ms mean and 0.027 ms p95. Rendered prebuilt and phone measurements are pending.

The headless full-city Powiśle drive at 13:00, seed 43, credited one running club and one cycling pack in 300 moving seconds.
