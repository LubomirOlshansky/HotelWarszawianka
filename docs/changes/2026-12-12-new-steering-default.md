- The car steers the new way: it turns in quicker, straightens up faster when you swap sides, and at high speed it needs a lift to make a tight corner (about 11 m at 50 km/h, 43 m at 100). Testers can compare with the old steering in DEV ("Strojenie: kierownica" → Stary).

## Backlog
- found and fixed in this change: with the new steering the Point steering ran into the Międzymurze's wall (it held the gas into a bend it could no longer make at speed) and cut a 42 m yard race link by 2.5 m (its aim controller overshot the quicker wheel); Point now lifts off for an aim past its turn and keeps its old wheel time

## Roadmap
- ticked: "Driving feel rethink: speed curves, steering, cars, upgrades, nitro (6 PRs, design 2026-12-10)" (the new steering as default, ahead of PR 4's brake-tap and body roll)

## Decisions
- none: a change of the car's own feel inside car.gd (no owner, pattern or budget across systems); the targets (10-11.5 m at 50 km/h, 40-48 m at 100) and the way back (DEV "Strojenie: kierownica" → Stary, `tune.turn` false) are in the final driving design and check_car_balance
