- Stuck rivals now honk, back up and take another way instead of slipping through cars

## Backlog

- fixed: In a junction wait, a town car already in the connector can clear first at low speed using swept body clearance. Rivals close up to stopped traffic at low speed and keep a detour only when the planner finds a different way to the finish.
- fixed: A stalled turn-back at a boundary can resume from its current road or connector when a forward route opens.
- fixed: Racer recovery uses the traffic horn and lane reservations, and limits each short reverse to 4 m at 1.5 m/s.
- fixed: Racer distance starts at the U-turn’s landing point, and reading a plan leaves search work to the slice budget.
- Busy real-car bench: a rival can still stand in a queue after the player has finished (the bench leaves the player's car at the finish; the game ends the race there). 8 such post-race DNFs in 60 draws with recovery on, 2 with the old drive-through rules. While a race is on, no rival stood longer than 16.3 s (old rules 22.9 s); player wins 49/60 vs 48/60. The bench reports this as `longest_racing_stall_s`.

## Decisions

- ADR-0039
- ADR-0047

## Evidence

Red lights, trams, walkers and ordinary following suspend recovery. An adjacent lane must clear the shared occupancy check and win a reservation. When the lane attempt fails, recovery records the blockage and replans from the driver’s physical cursor.

When the replan finds no route, the racer tries the physical steps again. The horn keeps its usual cooldown. Each short reverse checks the rear and stops with the tail on the current edge. The racer retries the adjacent lane through the shared reservation system. The unseen squeeze stays disabled for cars in view.

Set `NW_ACTIVE_RECOVERY=off` for the old recovery rules on the bench. The cursor and planner fixes apply in both modes.
