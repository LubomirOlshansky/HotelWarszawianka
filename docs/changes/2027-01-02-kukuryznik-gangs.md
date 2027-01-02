- Kukuryźnik gangs weave along Warsaw's kerbs by day and night. A bump sends scooters and riders tumbling, and everyone gets back up.

## Backlog
- found: a lone scooter never overtakes a car that holds a steady 50 km/h, since its top speed is 14 m/s (`SCOOT_TOP`, `OVERTAKE_PLUS` in `city_life.gd`).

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
- A third read: a gang could appear at once far up a straight street on Medium and High, and the radio told of gangs nobody had met. It now starts past the depth that the graphics level draws clearly, as cars do, and the radio waits until the driver has had it in view (`_check_gang_sight`). At 40 random kerbs a place was found at 22 on Medium and 19 on High (24 and 23 before), tried again every 5 s.
- Joined with the new town cars (#2321) and filmed again: a rider circled into a car that stood beside him, and on a bend the last riders did not see the cars next to them. A circle now waits for an empty lane, each rider looks along his own stretch of street and keeps to his line when he is behind his place. Five drives, 136 meetings with town cars, none through; in a sixth, cars that the test itself dropped beside a rider brushed him.
- A fresh look at the joined pictures found the fallen gang sitting in one another and handlebars through a railing. Each person and scooter now looks for its own free place on the pavement, off walls, fences and the car's lane (`_corn_spot`); `check_kukuryznik` asks for 1 m between them and for a bar that stops at a fence, at its corner too. Planning one fall takes about 125 µs (58 before), once a fall; the step itself costs the same. The light rider's body was open at the top, so from the front the head hung in the air; it is closed and has a collar.
