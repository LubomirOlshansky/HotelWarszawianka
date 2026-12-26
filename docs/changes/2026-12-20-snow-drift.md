- Winter roads in Realnie: the tail steps out in a hard corner and holds, a lift or a tap of the brake kicks it a little further, and straightening the wheel (or a touch of counter-steer) brings it back. No more slow spins on snow. Stops and pull-aways take a little longer; light corners and the motorway feel as before.

## Backlog
- fixed: Realnie on snow slowly spun at full lock (52 deg of slip after 3 s from 50 km/h, 62 deg after a lift-off; F 2026-12-22 "winter sliding")
- fixed: the bike of the coffee job kept Realnie's `weighty` and would have taken Realnie's winter changes; it keeps today's snow rules
- found: Realnie's dry stop at the fastest stage-3 nitro top is up to ~71 m longer than the rising chase shows (pre-existing, camera and balance owners; winter adds at most ~7 m and never more than today's winter rule above 80 km/h)
- found: police and rival fairness on snow is unmeasured with a real player car (Astra plan v2 §8, PR C)
- found: timed side jobs still keep the snowy road (docs/questions/2026-12-20-snow-on-jobs.md, unchanged)

## Roadmap
- added: "Winter: Realnie snow handling tuned on the phone (slide, kicks, catch, stop, launch)"

## Evidence
Owner: `car.gd` (the player's car physics, docs/architecture/systems.md); the road's snow reaches it only through `weather.gd` `feed_snow`. `tools/lane_driver.gd` plans with the same `grounded_brake`. No new node, script, allocation or draw.

Plan: Opus plan v1 and Astra 6.3 review + plan v2 (SR01-SR10), sections 4-8 and 10-12 (A0 fixture and PR A). Real car.gd on a flat plane, hatch, engine 0, default slider 0.65, Realnie, 60 Hz, free speed (`check_car_balance` prints these):

| Test | Dry | Snow on main | Snow now |
|---|---:|---:|---:|
| Full lock + gas from 50, slip at 1 / 3 s | 5.1 / 8.7 deg | 15.4 / 52.0 deg (spins) | 15.2 / 17.2 deg |
| Full-lock line (2-3 s) | 38.1 m | 40.2 m (spinning) | 50.1 m (1.32x) |
| Lift at 0.8 wheel: peak / +1 s | 3.8 / 3.5 deg | 62.1 / 36.2 deg | 18.7 / 18.0 deg |
| 6-tick brake stab at 0.8: peak / +1 s | 2.8 / 2.4 deg | 38.3 / 32.7 deg | 19.5 / 18.3 deg |
| Brake held at 0.7 / full lock, peak over 15 km/h | 39.9 / 89.2 deg | 89.3 / 90.0 deg | 19.4 / 21.5 deg |
| Catch after 2 s full lock: centre / -0.5 counter | 0.27 / 0.18 s | 1.35 / 0.77 s | 0.80 / 0.47 s (quick release 0.75 s, 15.8 m) |
| Stop from 50 / 80 | 9.5 / 23.7 m | 12.4 / 31.1 m | 14.2 / 30.9 m |
| 0-30 km/h | 0.98 s | 1.20 s | 1.42 s |
| 100 km/h lane change, max slip | 0.84 deg | 1.13 deg | 1.13 deg |

Dry identity: 40 dry runs x 900 steps (Realnie on three slider points, arcade on two; Classic, Point, arrows-like taps, road nitro, a dry-to-wet switch) traced 13 values per step on origin/main's car.gd and on this one: byte-identical. `check_car_balance` keeps the invariant (the winter's private state poisoned every step changes no dry drive). A trace of snow (0.001) is within 0.1 deg of dry.
