- START on a mission with its own place now shows you the way there, and you drive to it. Your car no longer jumps, and no longer lands among the tables of the pub THE TAPCZAN. A race works the same way: your rival waits in the ring and you drive there.
- Pick a chapter with START and its friend will greet you there, even for a replay or right after you declined. With the boar round-up enabled, its road route takes you to the nearest lane and the pin stays at the round-up.

## Backlog
- fixed: START put the car down at the mission's point; for beer pong that is the pub's front door, so after LEAVE the car stood between the wall and the terrace tables and could not drive off for about 20 s (F, build 24)
- fixed: the way to the pub let its arrow go 25 m before the ring, so it turned to the main story just before GO IN showed
- fixed: a finished chapter's friend stayed quiet on arrival after START
- fixed: after a decline, START still made the player drive 80 m away before the friend would greet again
- fixed: the boar round-up's start was outside the local lane search, so the pin only gave a straight arrow

## Evidence
- START on a race calls the rival into the ring (main.gd `_call_rival_out`, the same as in QUESTS). Functions only the old START used are gone (`greet_now`, `offer_at`, `start_called`, `go_in`).
- Owner: `play_start.gd` (`go` sets the quest pin, `put` only ever uses a lane), `quest_lines.gd` (`reach` on a pin). DRIVE THERE is gone from the posters, START does the same.
- `play_start.gd` puts the greeting request on the pin. `story_quests.gd` uses it at the normal walk-up distance and speed, then removes the pin when the friend greets. Dropping or replacing the pin cancels the request. `target_route.gd` finds a drivable lane for fixed pins outside its local search, and `full_map.gd` draws that route at any zoom.
- Guard: `check_offer_pairs.gd` presses START on every mission with a place, on the road and from the air: the car stays where it is and the pin is the mission's place. `check_tapczan.gd`: the pin ends only where GO IN shows.
- `check_offer_pairs.gd` also checks a replay on arrival, cancellation, a fresh greeting after a decline and the boar route at close zoom. `check_target_route.gd` checks the boar pin and its road endpoint.
