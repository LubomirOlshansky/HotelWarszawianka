- The cars pick up speed more gradually: the starter hatch now takes about 6 seconds to 100 km/h (was 3) and tops out at 116 km/h (was 108), and every racer and police car accelerates on the same curve, so races stay as close as before. Testers can compare with the old pull in DEV ("Strojenie: 0-100" → Stary).

## Backlog
- found: the racers' race_accel values were fitted on an old pull shape (fading with the road's speed, not the car's top) and the race planner's clock had no idea of the car's curve; both now come from one place, `pull_curve.gd` (C5 "shared acceleration" of the chases plan is done)
- found: the bounded race catch-up (+8 % from 3-7 s behind, the chases plan's recommended option) lets the race bench's pro beat Halina by 14-20 s (the On the tail mark fails); with today's catch-up the new curve keeps every mark, so this change keeps today's catch-up and the bounded one waits for F's call with those numbers
- the garage's engine stages still act through the car's pull, top and top-end share on the curve; the design's per-level numbers (-6 % 0-50, -10 % 50-100, +2 km/h) come with PR 3's car characters

## Roadmap
- ticked: "Driving feel rethink: speed curves, steering, cars, upgrades, nitro (6 PRs, design 2026-12-10)" (the 6 s curve as default with the rivals on it; car characters, upgrades and nitro still to come)

## Decisions
- none as an ADR: the one-curve rule for every road car that races or chases the player is recorded in docs/architecture/systems.md (`pull_curve.gd`) and city-ai.md, and guarded by check_car_balance (racers' stretch, launch cap, crazy drivers' own pull)
