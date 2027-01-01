- Respect is worth something at Mirek's now: from 100 respect his parts, nitro, looks and paint cost 10 % less, from 340 15 %, from 640 20 %.
- The Bolonez, the Kadilak and the Mruczelago pull much harder at speed, so every car in the garage is the best at something.
- Łuber rides pay about twice as much.
- The garage shows how well a car turns, and its real top speed.

## Backlog
- fixed: MOJE AUTO let you swap to a faster car during a race with a rival and still win the full pay
- found: tyre levels 2 and 3 turn the car only 4-5 % tighter each; numbers ready in docs/plans/2027-01-01-money-respect-cars.md (part 2), after the behind-view controls
- found: nothing tells the player that a discount step was just reached
- found: the rally pays nothing

## Evidence
`check_car_balance.gd` on the real car's pull, stock cars, before and after:

| Car | 0-100 km/h | 1 km | Top |
|---|---|---|---|
| Bolonez | 7.09 → 4.98 s | 34.6 → 33.5 s | 116 → 117 |
| Kadilak | 5.08 → 4.10 s | 32.3 → 31.3 s | 123 → 125 |
| Mruczelago | 4.04 → 3.61 s | 27.6 → 27.0 s | 152 |

A dry daytime five-star Łuber ride of 1 km: 34 → 63 zł.
