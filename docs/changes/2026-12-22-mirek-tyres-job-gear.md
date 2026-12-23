- Mirek's tyres now really turn the car tighter, the first set the most.
- Two new things at Mirek's for work: a warm bag that keeps the kebab hot twice as long (80 zł) and a soft seat that forgives your first mistake on every ŁUBER ride (150 zł).

## Backlog
- fixed: whole-game audit 2026-12-21, tyres: three levels (560 zł) left the turning circle unchanged. Grip only ended a slide sooner; the turn itself (`turn_pull`) had no part on it. The circle at 50 km/h, full lock: Realnie 15.4 → 12.6 → 12.0 → 11.5 m, Classic 10.7 → 9.8 → 9.3 → 9.0 m. Guard: `check_car_balance` drives the circle, slide included.
- fixed: a car that turns tighter (the Mjata today) lost ŁUBER stars and jars in the same bend; both now measure against the car's own turning. Guard: `check_car_balance`, every car on level 3 tyres.
- found and fixed by playing it: the seat's message waited behind the passenger's crash line and expired unread (guard: `check_ride_play`); the bag's own receipt row pushed the customer's words off the card, so it shares the tip's row.
- found: the police chip ("SZUKAJĄ CIĘ") covers the top of a delivery receipt when both come at once.
- found: the drift stadium lends its own car, so Mirek's tyres change nothing there.
- found: race results with bought tyres were not benched; rivals did not change, so a race with tyres is a little easier.

## Roadmap
- added: "Mirek's shop, part 1 (docs/plans/2026-12-22-mirek-shop.md)"
