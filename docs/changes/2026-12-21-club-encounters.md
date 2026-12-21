- Meet running clubs warming up and cycling packs slipping into single file on your drive through Warsaw.

## Backlog
- fixed: Scheduled club loops rarely put runners or cyclists in view during a short drive.
- found: On the Mac full-city census both club kinds show up in only 25 % of five-minute drives (target 40 %).

## Roadmap
- added: "E1a roadside running club and cycling pack encounters"

## Decisions
- none: packs.gd stays the owner of club timing and placement; no cross-system pattern changes.

## Evidence

The crossing extension waits for shared crossing protection in traffic. This change uses existing footways and cycle paths for the performances.

The five-minute census is `tools/street_sample.sh --clubs --hours=12:55,13:15`. It uses the street exposure owner's safe-area and road-level checks, the pack owner's action identity, and the existing draw-call counter.

A headless lane-graph replay found a readable club in 12 of 12 five-minute drives at those hours and both kinds in 8. At 11:15 the three routes added six preparation-window drives. Across all 18 drives, 18 found a club, 10 found both and no named club repeated within two minutes. The largest paired pack CPU increases were 0.0087 ms mean and 0.027 ms p95. Rendered prebuilt and phone measurements are pending.

The Mac full-city census at 12:55 and 13:15 (12 drives, 507 s) found a club in 10 of 12 drives (83 %, above the 80 % bar), both kinds in only 3 of 12 (25 %, below the 40 % target) and no repeat within two minutes. The headless replay overstates how often both kinds meet a real route.

The headless full-city Powiśle drive at 13:00, seed 43, credited one running club and one cycling pack in 300 moving seconds.

`tools/street_sample.sh` gained the `--clubs` census; it is a developer tool and no CI step runs it.

- `check_packs` checks the closest driving zoom (35 m) at 1170×2532 and 2532×1170 with the head outside the padded view and the tail inside the frame.
- `check_packs` repeats the tail guard at the farthest driving zoom (80 m) and checks that the wide view rejects a visible destination formation.
- `check_packs` verifies that the planner stays idle at driving speed in the helicopter view.
- `check_packs` opens Fotka and guards against planning through the inactive driving camera. Placement resumes when Fotka closes.
- `check_packs` rejects a deck above the road and a tunnel below it. `Exposure.on_level` compares the path to the road near the candidate and at predicted arrival, using the lane graph's 3 m tolerance.
- `check_packs` checks for an empty road estimate and no planned encounter at standstill with both null navigation and an empty track.
- `check_packs` starts each of the three performances with the real dialogue and chatter path. Each line is admitted and the pack subtree, live Node count and live Resource count stay steady.
