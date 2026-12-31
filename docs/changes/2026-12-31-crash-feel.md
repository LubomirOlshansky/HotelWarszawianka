- Crashes feel like crashes: straight into a wall the car springs back and turns out of it smoothly, instead of skidding off sideways. A post clipped with the edge of the bumper only knocks you aside; met in the middle it stops you.
- A car hit from behind swerves out of your way, a light nudge costs you little, and a hard hit spins the other car.
- In the view behind the car and inside it you now see and feel the hit: the camera is thrown forward a little and the body rocks. Calm mode keeps both views still.

## Backlog
- fixed: behind the car and inside it a crash never moved the camera (the lens was placed after the shake)
- fixed: slipping past a post near the bumper's edge, the engine slid the car back across the post and into a full stop
- fixed: thrown back by a hit, the brake pedal read COFA (reversing) though nobody was reversing
- fixed: seen from behind the car, the dust of a crash hung on the wall like stones; it is small there now and rises off the road
- fixed: main stood at the launch memory limit (800 of 800 MB in check_load_memory); 11 listopada now loads as it is made (the easter eggs went the same way on main)
- fixed: the real-car race guard judged one chaotic start (0.1 mm aside moves its finish by up to 14 s), so with the new Medium it was red on the server and green elsewhere; a slow time now has to come back from another start, and one of the four races may need one rescue kick out of a queue, which old and new Medium need equally often
- fixed: the check that plays the opening failed now and then on the server: its two games made the same shader cache folder at once; each has its own user folder now
- found: a car rammed next to another can slide into it for a moment, on every collision setting: the slide in traffic.gd `_swerve_away` never looks at the next lane
- found: at the Palm's ring in Kebabulo's job the card reads 0 m a little before the car counts as in (seen standing 9.8 m from its middle)
- found: with old Medium (the players' setting until now) check_stuck_spots failed 3 of 115 spots, one a stall in the W-Z tunnel, because the check drives with V1; it now takes `--collide=`. With the new Medium one is left, at Kino Muranów: the car leaves the stairs' foot for the lower middle of the forecourt, which the check reads as a fall

## Decisions
- ADR-0019
