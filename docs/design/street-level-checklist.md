# Street-level checklist: from the lane to the door

One list for the five skills that build the street a driver sees: `street-fronts` (ordinary houses),
`model-from-photos` (one-off buildings), `street-pass` (lane to kerb), `area-pass` (kerb to
threshold, squares) and `place-match` (the second look). Each skill keeps its own steps and gates;
what all five need stands here once (what to build first and the loop: `street-rounds.md`). Leave out a row only with the reason written down.

**The unit is a stretch, not a house**: one drive from turn to turn, both sides, up to the doors.

| # | Row | What must be true | Proof |
| --- | --- | --- | --- |
| 1 | Numbers | Every house, gate, side wall, yard and empty plot in the stretch has one number, the same in every picture: address, x,z, street side, facing, source and date, defect, owner, before and after | the ledger, numbered frames |
| 2 | Doors meet the pavement | At both edges of each door and shop window the sill meets the pavement **as drawn**, not the terrain's mean. Real steps, half-basements, arcades and ramps are named, not "fixed" | a close frame of each door on a slope; the site's ground check where one exists |
| 3 | Slopes | A buried or floating door is put right at that part of the ground floor. The eaves, the roof and the neighbours stay. Never move a whole house to its lowest corner | front elevation before and after |
| 4 | Neighbours | Side walls, gaps, gates, the houses on both sides and the step in quality at the stretch's two ends were looked at | frames past both ends |
| 5 | Lane to door | Kerb, crossings, dropped kerbs, trees, beds, parking and stops are where they really are; a walker gets through; no trap for the car | a drive, `check_stuck_spots.gd` where a trap was removed |
| 6 | One place, one story | Shop sign, door, passenger or counter, marker and reachable stop are in one frame, and the shop can sell what the job asks for | one frame, both maps |
| 7 | Behind and Inside | The stretch is driven both ways, by day and by night, with `--camview=7` and `--camview=6`, and the log shows that view was really on (skill `screenshot-review`) | clip or frames, with the log line |
| 8 | From above | The same stretch from the helicopter and the Classic view: roofs and outline unchanged | one frame each |
| 9 | Both cities | Runtime build and `--prebuilt` show the same | a pair |
| 10 | Frame cost | Same route, resolution, level and view, before and after: draw calls, triangles, p50 and p95, with the phone or renderer named. The phone measures a map batch, with a switch for each part (`street-rounds.md` section 6) | the numbers in the PR |
| 11 | Price | Accepted fronts or fixes, runs and rework, written down after the first stretch and used to choose the next | the ledger |

Why rows 2, 3 and 6 are here: F, 31 December 2026, on ground floors sunk in a slope. The checks for ordinary
fronts build on flat ground, so they can't see it.
Where evidence for a side is missing, write "no evidence" and take the next checked address.
