## Backlog

- fixed: racers keep braking for a stopped car until they have steered far enough aside to clear its body. When there is room, they creep forward and steer at the speed they are moving.
- fixed: a racer edging aside at a crawl keeps its nose within the angle a car can steer at that pace (SIDE_SLOPE). Before, it turned to 40-45° on Rondo Dmowskiego and stood with a corner in the next lane, where the night-meet pack drove through it.

## Decisions
- none: a fix inside the racer branch of traffic.gd's drive and placement (owner traffic.gd, ADR-0047 unchanged); no cross-system pattern
