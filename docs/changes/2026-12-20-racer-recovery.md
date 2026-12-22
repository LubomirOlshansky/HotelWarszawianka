- Stuck rivals now honk, back up and try another way. A rival that needs the town's gridlock release forfeits its place against the player.

## Backlog

- Recovery follows a stationary queue to its stop line, including where a red-light queue blocks a crossing connector.
- At a sharp lane seam, the swept clearance check now uses the angle the car's body can turn in the first frame. At Rondo Czterdziestolatka the full angle between the connector and the next street made a clear opening look occupied.
- fixed before merge: Kebabulo stays off the recovery ladder and keeps the town's own way out of a knot (`race_knot` under RACE_KNOT_LAST). With the ladder he stood nose to nose with a town car for the whole race in most Busy draws: 0 of 8 home in 300 s. The Busy check passed on one lucky draw. A plan surcharge on short signal blocks (`short_signal_queue`) cost him another 35 s or so and is gone. Now 11 of 11 Busy draws finish in 179-257 s, level with the game before the ladder. check_kebabulo_race drives six races over several traffic draws.
- found: in Busy traffic Kebabulo still drives through 2-15 town cars a race, as he did before (race bench's overlap count). In one draw of 11 he stood 38 s at Rondo Czterdziestolatka, also without this change.
- found, open for build 23: in the full race matrix of the joined racer code (#1855) against #1843, 352 of 497 races finish against 353, seen slips are 22 against 6, and in Busy a car from the back of the night-club pack misses the 420 s limit in 3 of 7 draws (0 of 7 on #1843), standing in a jam it no longer drives through. Those races have no player.
- found: when the player never leaves the start line, a rival can freeze behind them for the whole race (`halina/first/leszczynska/low-s3/stopped`, 3 of 120 races, also on main).
- found: town cars drive into a racer's side at about 12 m/s at the Rondo Czterdziestolatka crossing.
- found: the ladder's quick-nerve branches (`short_waits`) have no user now that Kebabulo is off it. Remove them, or give him the ladder back once it can clear a nose-to-nose standoff.
- The round-seven legacy matrix finished the same 353 of 497 rows as `r3-full-off.json`. Zero rows finished only with recovery off. The bench command still flags four recorded passes. No crawl, Chase balance, Crazy pace and On the tail also fail in the recovery-off report.
- fixed: At the grid, a moving town car keeps yielding when its path crosses a car held for the start. On Tamka this prevents a town car from reaching into the rival's lane while it queues to turn onto the same street.
- fixed: Recovery uses the crossing look's obstruction distance to distinguish a blocked street from a blocked departure. After the lane attempt, a street blockage sends the rival back with the current road blocked. If the same obstacle survives a departure replan, the next retry moves on to the turn-back. The rival uses the crossing gap to make room for the U-turn.
- fixed: A road walled across every lane stays out of the rival's plan for two minutes, giving it time to back out and take the detour.
- fixed: In a junction wait, a town car already in the connector can clear first at low speed using swept body clearance. Rivals close up to stopped traffic at low speed and keep a detour only when the planner finds a different way to the finish.
- fixed: A stalled turn-back at a boundary can resume from its current road or connector when a forward route opens.
- fixed: Racer recovery uses the traffic horn and lane reservations, and limits each short reverse to 4 m at 1.5 m/s.
- fixed: Racer distance starts at the U-turn’s landing point, and reading a plan leaves search work to the slice budget.
- When the physical recovery attempts leave a rival boxed in, 36 more seconds of stationary blockage let it use the town's six-second gridlock release. This exceeds both the 30-second red phase and the 16.3-second maximum in-race stall from the Busy real-car bench. Traffic controls and more than a metre of movement by the rival or the blocking car reset the wait. The failure stays with the rival for the race and its finish cannot beat the player. Races without a player still record the physical finish order.
- When recovery considers an alternate departure, it compares the planned time around the blockage, including any retreat along the connector, with the original plan plus the remaining road-memory wait. A temporary closure can send the rival around a short detour. When waiting is faster, the closure is rolled back and the usual gridlock release can still run.
- A rival that retreats to the start of a U-turn can resume its forward route once the road reopens. The gridlock release also takes that route if the rival is still at the start of the arc. On Mike's seed-four Tamka replay, the round-five release on Ludna sent him through the old turn and back into the queue. In round six he takes Książęca and finishes in 251.8 seconds.
- Round six finished all 18 replays and 353 of 497 rows in the full legacy matrix. Every row that finished with recovery off also finished with it on. Compared with round five, mean stopped time fell from 19.93 to 19.81 seconds. Overlaps rose from 230 to 232, seen slips from 11 to 14, and races using the last rung from 10 to 13.
- Busy real-car bench: a rival can still stand in a queue after the player has finished (the bench leaves the player's car at the finish; the game ends the race there). 8 such post-race DNFs in 60 draws with recovery on, 2 with the old drive-through rules. While a race is on, no rival stood longer than 16.3 s (old rules 22.9 s); player wins 49/60 vs 48/60. The bench reports this as `longest_racing_stall_s`.
- The 14 seen slips in the round-seven legacy matrix (5 with recovery off) all come from the last rung, the town's gridlock release, used only in a race; each such rival is marked failed and can't beat the player. The matrix's 497 rows hold 496 different draws: `halina/ladder/tamka/heavy/average` is listed twice. A queue at a light excuses a rival's stand only while that light is red; the lights run on the traffic clock, so the excuse never outlasts one red.

## Decisions

- ADR-0039
- ADR-0047

## Evidence

Red lights, trams, walkers and ordinary following suspend recovery. An adjacent lane must clear the shared occupancy check and win a reservation. When the lane attempt fails, recovery records the blockage and replans from the driver’s physical cursor.

When the replan finds no route, the racer tries the physical steps again. The horn keeps its usual cooldown. Each short reverse checks the rear and stops with the tail on the current edge. The racer retries the adjacent lane through the shared reservation system.

Set `NW_ACTIVE_RECOVERY=off` for the old recovery rules on the bench. The cursor and planner fixes apply in both modes.
