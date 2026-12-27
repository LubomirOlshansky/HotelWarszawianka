- START on a mission with its own place now shows you the way there, and you drive to it. Your car no longer jumps, and no longer lands among the tables of the pub THE TAPCZAN.

## Backlog
- fixed: START put the car down at the mission's point; for beer pong that is the pub's front door, so after LEAVE the car stood between the wall and the terrace tables and could not drive off for about 20 s (F, build 24)
- fixed: the way to the pub let its arrow go 25 m before the ring, so it turned to the main story just before GO IN showed

## Evidence
- Owner: `play_start.gd` (`go` sets the quest pin, `put` only ever uses a lane), `quest_lines.gd` (`reach` on a pin). DRIVE THERE is gone from the posters, START does the same.
- Guard: `check_offer_pairs.gd` presses START on every mission with a place, on the road and from the air: the car stays where it is and the pin is the mission's place. `check_tapczan.gd`: the pin ends only where GO IN shows.
