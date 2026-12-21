- In the night meet the rivals racing beside you no longer vanish at the finish line; they drive on and take their places at the stadium out of view. Steering with the default strip in the drag no longer shifts gear by accident.

## Backlog

- fixed: OP21-A1 (S2, Opus 5.6 review 21 Dec): `_race_done` parked every racer straight into the stadium ring 190 m away, so the pack in view vanished at the finish (since #1773 moved the finish off the plaza). Racers in view now go to the ring from `_ring_late` once off screen, at the latest when meet 2 starts; Darek and Lena's drift waits for theirs. Guard: check_street_meet "OP21-A1" (no racer in view moves at the finish; fails with 6 of 6 jumped on the old code)
- fixed: OP21-A2 (S2): the drag's tap-anywhere shift (#1830) took the default sliding strip's touch, so putting the steering thumb down shifted up (x0.40 pull for 1 s). The strip is now excluded as the arrows are. Guard: check_street_meet "OP21-A2" in both hands
- fixed: OP21-A7 (S3, latent): a drag shift could be taken while the tree is paused

## Roadmap

- ticks: "Night meet Phase A: active, fast, fair (A1 bugs, A2 shared finish, A3 no standing, A4 race gaps, A5 drag timing)"

## Decisions

- none: owners unchanged (street_meet.gd stadium cast, hud.gd allows_drag_shift_touch)
