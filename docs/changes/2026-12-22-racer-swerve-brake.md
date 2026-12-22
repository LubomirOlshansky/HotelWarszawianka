## Backlog

- fixed: racers keep braking for a stopped car until they have steered far enough aside to clear its body. When there is room, they creep forward and steer at the speed they are moving.
- fixed: a racer edging aside at a crawl keeps its nose within the angle a car can steer at that pace (SIDE_SLOPE). Before, it turned to 40-45° on Rondo Dmowskiego and stood with a corner in the next lane, where the night-meet pack drove through it.
- fixed before merge: the brake is for streets only. Inside a junction the sideways step is not tracked, so the brake never let go (Kebabulo stood 10 s; check_kebabulo_race now drives that traffic draw).
- fixed before merge: the brake also lets go while the recovery ladder works on a jam. With both on, Mike's detour never ended (check_race_planner).
- found: night-meet cars still brush in the pack (12 average races: Low 37, Busy 82 overlaps, as before this fix). This change removes one cause, the stopped car a racer steers round.

## Decisions
- none: a fix inside the racer branch of traffic.gd's drive and placement (owner traffic.gd, ADR-0047 unchanged); no cross-system pattern
