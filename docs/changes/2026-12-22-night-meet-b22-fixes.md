- The stadium scene stays in view when the drag pin arrives. A lit patrol car marks the raid and the searchlight explains how to escape, including in Calm mode. Tap free screen space on green to shift in the drag. The minimap drops racers as they finish.

## Backlog

- fixed: NM-03, the second raid released the stadium cars while they were still in view
- fixed: NM-04, the second raid lacked an escape instruction and its searchlight disappeared in Calm
- fixed: NM-05, touch shifting lacked an instruction below yellow and required aiming at the dial
- fixed: NM-01, finished racers and inactive drivers lingered on the minimap

## Decisions

- Retire the stadium cast and its reserved patrol car once the player is over 150 m away and the cars are off camera. Check the moving beam against the car's swept path on the existing quarter-second tick.
- Keep drag staging available during a pursuit started by the stadium searchlight. GAZ, HAMULEC and other HUD controls keep their own touch input.

## Evidence

- The headless meet check exercises quit, reopen, reserve reuse, and checkpoint restore with the real police and traffic pools. Its OK line reports the maximum and mean time for the stadium quarter-second tick.
