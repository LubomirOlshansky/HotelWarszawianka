- Kukuryźnik gangs weave along Warsaw's kerbs by day and night. A bump sends scooters and riders tumbling, and everyone gets back up.

## Roadmap

- ticked: "City life: Kukuryźnik e-scooter riders (F, 2026-11-19)"


## Evidence

- Over 60 seconds in each direction, peak acceleration was 2.372 m/s² and peak turn rate was 1.550 rad/s. Riders completed four circles and passed one another in both directions.
- At 15, 40 and 70 km/h, the flat-road flights reached 0.88, 1.57 and 2.40 m of lift and covered 2.55, 5.48 and 9.00 m including the slide. All remounted within 6.87 s. One hit at the rear bowled down all five within two seconds.
- The existing corn MultiMesh draws every part. The headless stress check gave a 125 µs peak move with six duos airborne, 133 µs in recovery and 68 µs with gangs off. Six forced launches together took 262 µs to plan. The phone benchmark is pending.
- Filmed from behind the car by day and night: the gang rode through a car standing at the kerb and fell under traffic. They now ride round it, fall on the pavement side and set off beside the car; `check_kukuryznik` holds the first. The scooters got a red rear light for the night.
- Played with touches (play-tester): hits, pause and view change in mid-flight, slow pass, helicopter, night and a standing car held; the grumble after a hit never showed. Cause: the chatter budget counted it after the gang's own hello and only let such answers through while driving. It now has its own key in `chatter.gd` and is tried again until he rides off. A radio caption or card on the screen still comes first.
- A second play test drove into them while they were getting up: the car went through. They now fly again from where they are, keep out of a car that stands or creeps, and run round it to the scooter (`_check_down` in `check_kukuryznik.gd`). The grumble comes while they still sit and stays its full 4 s, hit from the front and from behind.
- A code read found four faults, now fixed and guarded. Town cars drove through the gang: riders squeeze past them along the kerb, and a car brakes for a rider in its way or on the ground (`street_riders` in `traffic.gd`; `check_traffic_bodies`, `check_kukuryznik`). A car at just under 12 km/h went through them. The way back to the scooter could lead through a wall. A stopped police-scooter rider had colours on the wrong parts and no phone. In two drives of 73 s with cars sent at the gang, 53 meetings and none through.
- A second read, of everything that merges together: the gang would have ridden into a lane closed by road works. It now stops before one, queued, also when the works come up after it, and is never born at one. Its riders, lying down too, also count for cars that want to move over beside them.
