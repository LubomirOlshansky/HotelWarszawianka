- The closest cars in the behind-the-car view have twelve new low-poly bodies with shaped lamps, wide tyres and more distinct silhouettes.
- Upright headlamps and distinct grilles make traffic easier to read from the front, and brake lights show who is slowing or waiting in a queue.

## Backlog
- fixed: waiting and braking cars near the player showed no brake lights outside town-manners traffic
- found: the launch memory check has 10 MB of room left (790 of 800 MB); the next activity to load late is one of rave.gd, boat_race.gd, street_meet.gd (TD-55)

## Evidence
`near_cars.gd` draws at most 12 cars within 55 m (kept to 62 m), only through the street lens and never on Blocks. Each body is 804 to 888 triangles, each padded family 914 to 976.
It adds 1 to 3 draws in the main pass (135 -> 136, 154 -> 157, 161 -> 163 at three spots, High by day) and as many in the sun's shadow; an empty batch hides. Scripts: 0.018 ms mean and 0.050 ms p95 with 60 cars on a cloud CPU.
Low, Medium and High draw at most 4 detailed cars, Ultra and Max up to 12 (on the A56 at High: +0.07 ms at the median with 4, +0.17 with 12). A level sets its own number of detailed cars with `lens_cars` in tiers.gd (0 turns them off; try one with `--gfx=lens_cars=0`). `--near-cars=off` gives the plain bodies in the same build.
