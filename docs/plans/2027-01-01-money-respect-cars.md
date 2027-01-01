# Cars, tuning, prices, money and respect (1 January 2027)

Ask (F, 2026-12-31 to 2027-01-01): tune the cars and the tuning, then "think through money, prices and respect too".
Scope: numbers, one small rule. New systems go to the list at the end. Saves keep every car, part, złoty and respect.

## What there is today (measured 1 January on `8fa8edd94`)

Earning in real play (PostHog, 21 December to 1 January, few players, builds 21 to 27 mixed): 20 to 35 zł a minute:
about 300 to 450 zł after 15 minutes, 1,300 to 1,600 after an hour, about 4,000 after a three-hour evening. 36 players opened MY CAR,
8 came to Mirek, 3 bought an engine stage, 2 tyres, 3 a car (Mjata, Mjata, Kadilak). Nobody bought the Bolonez, Paszat, Bawarka or Mruczelago.

| Car | zł | Top km/h | 0-50 s | 0-100 s | 1 km s | Circle at 50 km/h, m | Verdict |
|---|---|---|---|---|---|---|---|
| Hatch | 0 | 116 | 1.80 | 5.99 | 34.1 | 12.6 | |
| Bolonez | 300 | 116 | 2.05 | 7.09 | 34.6 | 14.8 | worse than the free car in everything |
| Paszat | 600 | 119 | 1.32 | 4.78 | 32.7 | 13.2 | the launch: clear |
| Mjata | 800 | 128 | 1.76 | 5.25 | 31.6 | 9.6 | the corners: clear |
| Kadilak | 900 | 123 | 1.54 | 5.08 | 32.3 | 17.5 | dearer than the Mjata, worse in the corners and not faster |
| Bawarka | 2,500 | 148 | 1.31 | 3.49 | 27.4 | 10.2 | the launch king: clear |
| Mruczelago | 4,000 | 152 | 1.47 | 4.04 | 27.6 | 11.0 | the dearest car loses to the Bawarka over 1 km |

Parts (shared by every car): engine 120/220/320, each stage felt (0-100 from 5.99 to 4.91, 4.17, 3.63 s). Tyres 100/180/280: the
first level cuts the circle by 20 %, the second by 5 %, the third by 4 %, which nobody feels for 460 zł. The card has no bar for turning.

Money per minute of the run (median): kebab 55, rescue 68, race 86, cow and striker lift 96 to 118, bus tour 60, electric tow 88,
trend job 29, **Łuber ride 18**. Respect: +100 for the first win over each rival, +100 for First Steps, 10 to 40 for a job. It opens one car
(Mruczelago, 640). The ladder's gates are off (`ANY_ORDER`, F), so above that respect does nothing.

## The curve

| When | Has | Buys |
|---|---|---|
| 15 min | 300-450 zł, about 100 respect | tyres 1 + engine 1 (198 zł with the discount) and a paint or a roof load, or the Bolonez |
| 1 hour | about 1,500 earned, 300-400 respect | the parts to level 2, nitro and the Bolonez or the Paszat |
| an evening | about 4,000 earned, 640+ respect | all the tuning (1,256 zł at 20 % off) and two or three C cars |
| big goal, a second evening | | Bawarka (2,500, or free for a won drag), Mruczelago (4,000, from 640 respect) |

**Respect is how Mirek treats you**: his own work (parts, nitro, looks, job gear, roof loads, paint) costs 10 % less from 100 respect, 15 % from 340,
20 % from 640. Cars keep their price, so the big goal stays big. The steps are ladder thresholds, and a loss never takes respect below one already
reached (`road_rules.respect_floor`), so an earned discount stays. It gives; it locks nothing that was open.

## Changes (after one Astra critique, 1 January)

Two parts, so that the steering is not changed by two threads at once. **Part 1** (by 2 January): everything but the lines marked part 2. **Part 2** (after
"Improve controls for the behind view" is on main): how the cars turn.

1. **Cars** (race classes the same at every engine stage):
   - Bolonez: top 1.0 → 1.01, pull 0.88 → 0.92, high 0.7 → 1.2. 0-100 in 5.0 s (7.1 before, the free hatch 6.0); still the slow turner.
   - Kadilak: top 1.06 → 1.08, high 0.65 → 0.95. 0-100 in 4.1 s (5.1), 1 km in 31.3 s (32.3): the C car for straights.
   - Mruczelago: pull 1.15 → 1.19, high 0.6 → 0.8. 1 km in 27.0 s (27.6): now ahead of the Bawarka, which keeps the launch. Part 2: turn 1.0 → 1.1.
2. **Tyres** (part 2) levels 2 and 3: turn 15/20 % → 18/26 % (circle 10.1 → 9.3 → 8.7 m). Not 30 %: with the Mjata's own turn that gets twitchy (Astra).
3. **The card**: a TURN bar (own turn × tyres) in place of grip, which hardly moves the circle; the real top speed (the hatch said 108, drives 116).
4. **Respect discount**: `upgrades.gd` `price`, and `garage.gd` `price_now` for tiles, rule, goal, purchase. The buy button says it.
5. **Łuber**: 15 zł + 9/km → 25 zł + 20/km. City rides are 0.6 to 1.5 km, so a five-star one pays 52 to 77 zł instead of 29 to 40.
6. MOJE AUTO is closed during a race with a rival: he was matched to the car on the start line, so a swap to a faster one won full pay.
7. List prices stay (F: low beta prices).

Free driving (its own thread): about 10 zł a minute at most from daring streaks, 30 zł and 10 respect for a rival at the lights.

Proposed for the race leagues (after the 7th): first place on a new track 120/160/200/240 zł by league, a cup 250/400/600/900 zł, +40 and +100 respect:
about 4,000 zł and 800 respect for everything.

Guards: `check_car_balance.gd` (`_worth`, classes at every stage; part 2: 6 % a tyre level), `check_garage.gd` (discount steps, shown = paid, goal by respect), `check_rides.gd`.

## After the 7th

Race leagues; pay that rises with race class; Maluszek and test drives (planned); something respect opens that can be seen in the street; a note when a
discount step is reached; parts per car; pay for the rally.
