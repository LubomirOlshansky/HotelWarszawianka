- Crashes feel like crashes: straight into a wall the car springs back and turns out of it smoothly, instead of skidding off sideways. A post clipped with the edge of the bumper only knocks you aside; met in the middle it stops you.
- A car hit from behind swerves out of your way, a light nudge costs you little, and a hard hit spins the other car.
- In the view behind the car and inside it you now see and feel the hit: the camera is thrown forward a little and the body rocks. Calm mode keeps both views still.

## Backlog
- fixed: behind the car and inside it a crash never moved the camera (the lens was placed after the shake)
- fixed: slipping past a post near the bumper's edge, the engine slid the car back across the post and into a full stop
- fixed: thrown back by a hit, the brake pedal read COFA (reversing) though nobody was reversing
- fixed: seen from behind the car, the dust of a crash hung on the wall like stones; it is small there now and rises off the road
- found: at the Palm's ring in Kebabulo's job the card reads 0 m a little before the car counts as in (seen standing 9.8 m from its middle)
- found: with old Medium (the players' setting until now) check_stuck_spots failed 3 of 115 spots, one a stall in the W-Z tunnel, because the check drives with V1; it now takes `--collide=`. With the new Medium one is left, at Kino Muranów: the car leaves the stairs' foot for the lower middle of the forecourt, which the check reads as a fall

## Decisions
- ADR-0019
