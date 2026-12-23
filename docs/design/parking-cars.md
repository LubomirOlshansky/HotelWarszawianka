# Cars that park and pull out: the plan (F, 2026-12-23)

F: "cars leaving a parking spot and others parking could come into the game, that would be a very
cool mechanic, and it would look good in the reels too." Only from places where parking is allowed.

Research and map measurements: [2026-12-23-parking-cars.md](../research/2026-12-23-parking-cars.md).
**Built 23 Dec: steps 0 and 1** (862 places; `parking_moves.gd`; the A56 number is owed). **Status: F approved steps 0 and 1 (driveways) on 23 Dec; steps 2 and 3 wait until F has seen them.** For a build after 23. A second Opus review read it against the code (section 8).

## 1. What the player gets

1. **A car comes out of a yard or a car park.** It rolls down the driveway, stops with its nose at the street, blinks and waits for a gap. Then it turns out and drives off as ordinary traffic.
2. **You let it out.** Slow down for it and it goes first and thanks you with its hazards. Honk or drive on and it waits. Nothing is lost.
3. **A car turns in.** Ahead of you a car indicates, slows and disappears into a driveway or takes a free bay.
4. **You take the spot.** A bay that has just emptied is yours if you stop in it: a stamp, a little respect and a grumpy line from the driver who wanted it. Finding a place to park is the city's oldest joke; now you can win it.

## 2. Rules

1. Only legal places: driveways and mapped or painted bays, at least 10 m from a junction. Never a pavement, hatching, zebra or stop.
2. Turning out uses the nearest lane only: a right turn, or either side on a one-way street. Crossing the oncoming lane is out.
3. **The player is never surprised.** The car starts only if the player has passed, has slowed to let it out, or needs longer to arrive than the whole move, plus getting up to speed, plus 2 s. Each path's duration is baked. Until its nose enters the lane it can still stop.
4. Turning in never blocks the player: it starts only when the lane will be clear again before the player gets there.
5. Any contact, or something in the next step of its path, stops the car. It waits, and carries on when the way is free.
6. Nothing starts during a race, a chase of the player, a story scene, the first lesson, or near a delivery ring, story entrance or checkpoint. One already in the lane finishes.
7. At most two such cars near the player. They appear and leave out of view.

## 3. How it is built

**Owner:** new `parking_moves.gd` (row in `city-ai.md`). It decides and steers; `traffic.gd` still owns the cars and `soft_things.gd` the parked instances. No ordinary car gets a new test in `_drive`: that is what made the town manners too dear.

- **The list, made offline.** `tools/parking_moves.py` reads `centrum.json` and `lots.json`, joins service-road pieces, tests each path (straight + arc + straight, with the real size of the car) against posts, trees, walls, gates, kerbs and parked cars, and writes `game/data/parking_moves.json`: place, lane and metre, kind, path, duration, the lane span it sweeps. The game never searches for a path. A check fails when the map changed and the file did not.
- **Choosing.** Twice a second, from a cell list ahead of the player.
- **The car.** A pool car in no lane until it goes, so `_drive` returns early for it. While it swings it holds its lane, its held metre follows its rearmost point, and its live position and speed go to `update_near_occupant` every tick. First version: single-lane streets, and multi-lane ones only when the next lane is clear too, because a car behind changes lane after 1.6 s.
- **Handing over.** `unpark()` sets the speed to 0 and leaves the car outside the pool's care. One new release function in `traffic.gd` keeps the speed and the angle, clears `persistent` and assigns manners. A check counts the pool before and after.
- **Contact.** `_shove` ignores parked cars today. The mover stops on contact and gets its own shove answer; the overlap check includes it.
- **Turning in.** An ordinary car already on that street gets a stop order (the buses' `halt_*`, right-hand places only, a bounded and cached route search). It drives in, and is released once out of view.
- **Bays (step 2).** Out of view the bay's instance is lent by `soft_things.gd` in a new LENT state, which also covers a sector unloading, a reset and the fences switched to hard. Cars by landmarks are fixed and stay out of the list. The list carries body and paint, worked out from the bay's seed, so the pool car matches as closely as the simpler parked model allows.
- **The beat.** Silent cars are traffic. The thank-you, the taken spot and any spoken line go through `road_rules.gd` like other small moments.

## 4. Steps (one PR, one fresh thread each)

| # | Step | Days |
| --- | --- | --- |
| 0 | The tool, its list, flat plots of ten places for F, one staged car on a test flag, script cost in the cloud | 2.5 |
| 1 | Cars come out of driveways; letting one out; `--parking=` flag for films; check; play test | 3.5 |
| 2 | Cars leave the street-side bays; you take the freed spot | 4 |
| 3 | Cars turn in and park | 3 |

About 13 agent-days. **Stop after step 1** if a car is seen less than once in 3 minutes of driving, or if the phone says no.

Not in this plan: kerbside parking on side streets. In the game Hoża and Wilcza are 5.5 m wide, so a parking lane needs those streets re-laid (skill `road-design`, a re-bake, the audit). It is the step that would make parking look like the real Warsaw, and a project of its own. Hiding from the police by parking in a row belongs to the police thread, after its search circle.

## 5. Cost

- Draw calls: +0 expected, the cars come from the traffic pools and count inside today's car limit.
- Script: nothing per ordinary car; at most two movers and a choice twice a second. Guess: under 0.05 ms on the A56, **not measured**. Limit +0.10 ms; above it, off by one constant. The A56 run needs F's word.

## 6. Reels

`--parking=X,Z@T` (several with `;`) plays one move at a set second, the same every run. The still-reel rig can read the same paths, so its cars also use only legal places. Step 1 is enough for that.

## 7. Done means

On ten drives of 5 min: no contact with a player who drives normally, no knot behind a mover, no car seen appearing or changing, the pool count unchanged. At least one car seen per 3 minutes. A56 bench within the limit. `play-tester` tries the wrong moments: standing across the driveway, driving into the turning car, a chase starting.

## 8. What the review changed

- The first draft let a car start with the player 3 s away, although the move takes 3-5 s and handed the car over standing still. The start now depends on the whole move.
- The first draft built on street-side bays, with kerbside parking on Hoża and Wilcza as a 4-day step. The review showed those streets are too narrow. Measuring again for a better source found the driveways, about nine times the street length.
- A mover would have pushed through the player, swung into a car changing lane, and leaked from the pool. Each has a rule and a check now.
- Taking the spot moved ahead of cars that park.
