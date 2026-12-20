# ADR-0044: On a snowy road the player's own Classic wheel drifts; everything else keeps the plain snow

- Status: proposed (lands with #1750)
- Date: 2026-12-20
- PRs: #1524, #1750
- Area: gameplay
- Owner: game/scripts/car.gd (`_drift_ok`, `snow_window`, `_arcade_decay`, `_swing_step`, SNOW_* / SWING_*); the road's snow only through weather.gd `feed_snow` (main.gd's one call)
- Guards: verify step `carbalance` (check_car_balance.gd `_snow` and `_snow_drive`: the real car on a flat plane, dry vs snow slip and circle bands at 30/50/100 km/h, catches, Point and GROUNDED never swing, a dry road unchanged); `handling` and `steering` (dry let-go and turn cases unchanged)

## Context
F 2026-12-20: "on snow the car should handle differently, drift more". Snow (#1524, 11 Dec) cut the
sideways grip 35 %, but the arcade slide dies in ~0.07 s, so it barely felt different. Opus plan v1
then Astra 6.3 review and plan v2 (/mnt/project-files/snow-drift/) found that a plain bigger grip loss
also slides at a crawl, on the motorway, in Realnie and under Point steering, where it hurts.
Measured on the real car (hatch, default slider, full wheel and gas, held speed): slip 4.0 deg dry
-> 12.8 deg snow at 50 km/h on the same circle (10.8 / 9.3 m); 2.0 -> 3.3 deg at 100 km/h.

## Decision
- The road's own snow (`SNOW_GRIP` 0.35, `SNOW_BRAKE`, `SNOW_SPIN`) is every car's and handling's.
- The drift on top (extra slide `SNOW_SLIDE`, the gas-held power slide, the lift and brake kicks) is
  only for the player's own Classic wheel on the arcade handling (`_drift_ok`): never Point/Fixed
  aiming, GROUNDED, the bike, the drag, a wall's line, a contact; and only inside `snow_window`
  (full 47-68 km/h, none from 99 km/h).
- Straightening the wheel or steering against the slide always catches it within a second.
- Default players get the drift at „Gra" (`snow_feel` 1.0); DEV „Zima: drift" Mniej 0.8 / Mocno 1.1
  is session only. Races and other timed runs drive dry (`feed_snow` with busy and not a job); side
  jobs keep the snow (parked question 2026-12-20-snow-on-jobs).
- No AI car reads the drift: `feed_snow` reaches only the player's car, traffic (its own SNOW_SLOW)
  and crash scenes; drift_car.gd (a car.gd child, the stadium's) is never fed snow.

## Consequences
Winter side jobs ask more of the thumb; „Mniej" is the way back for a tester. A new driving mode or
car that should drift on snow joins `_drift_ok`, not a copy. A change that makes snow reach the car
outside `feed_snow` breaks the timed-runs-are-dry rule.

## Revisit when
F's phone check (22zzsnowdrift1) picks another step than Gra, or the snow-on-jobs question is answered.

## History
- 2026-12-20: written with #1750.
