- Stuck rivals now honk, back up and try another way. A rival that needs the town's gridlock release forfeits its place against the player.

## Backlog

- Kebabulo's short waits now start the recovery ladder sooner. Recovery follows a stationary queue to its stop line, including where a red-light queue blocks a crossing connector. In Busy traffic at Nowy Świat, the old ladder turned him back toward Rondo de Gaulle before Plac Trzech Krzyży. With recovery off he squeezed through a visibly occupied gap at 18.5 seconds. The story check counts verified traffic-control yields separately from its eight-second stand limit.
- At a sharp lane seam, the swept clearance check now uses the angle the car's body can turn in the first frame. At Rondo Czterdziestolatka the full angle between the connector and the next street made a clear opening look occupied. Kebabulo finishes Busy in 237.7 seconds. His longest stop lasts 15.4 seconds, with a maximum of 6.1 seconds outside traffic controls and zero drive-throughs by the race bench's measure.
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
- The 14 seen slips in the round-seven legacy matrix (5 with recovery off) all come from the last rung, the town's gridlock release, used only in a race; each such rival is marked failed and can't beat the player. The matrix's 497 rows hold 496 different draws: `halina/ladder/tamka/heavy/average` is listed twice. A queue at a light excuses a rival's stand only while that light is red; the lights run on the traffic clock, so the excuse never outlasts one red (Kebabulo check: no single yield over 29 s, a yield pauses the 8 s stand count instead of clearing it).

## Decisions

- ADR-0039
- ADR-0047

## Evidence

Red lights, trams, walkers and ordinary following suspend recovery. An adjacent lane must clear the shared occupancy check and win a reservation. When the lane attempt fails, recovery records the blockage and replans from the driver’s physical cursor.

When the replan finds no route, the racer tries the physical steps again. The horn keeps its usual cooldown. Each short reverse checks the rear and stops with the tail on the current edge. The racer retries the adjacent lane through the shared reservation system.

Set `NW_ACTIVE_RECOVERY=off` for the old recovery rules on the bench. The cursor and planner fixes apply in both modes.
