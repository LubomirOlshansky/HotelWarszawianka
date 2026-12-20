- Stuck rivals now honk, back up and take another way instead of slipping through cars

## Backlog

- fixed: Racer recovery uses the traffic horn and lane reservations, and limits each short reverse to 4 m at 1.5 m/s.
- fixed: Racer distance starts at the U-turn’s landing point, and reading a plan leaves search work to the slice budget.

## Decisions

- ADR-0039
- ADR-0047

## Evidence

Red lights, trams, walkers and ordinary following suspend recovery. An adjacent lane must clear the shared occupancy check and win a reservation. When the lane attempt fails, recovery records the blockage and replans from the driver’s physical cursor.

When the replan finds no route, the racer tries the physical steps again. The horn keeps its usual cooldown. Each short reverse checks the rear and stops with the tail on the current edge. The racer retries the adjacent lane through the shared reservation system. The unseen squeeze stays disabled for cars in view.

Set `NW_ACTIVE_RECOVERY=off` for the old recovery rules on the bench. The cursor and planner fixes apply in both modes.
