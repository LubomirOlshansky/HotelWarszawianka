- When you take a mission on the map and drive to it, a line at the top names it with the distance and an ✕ to call it off, and no other job, ride or call comes up on the way.

## Backlog
- fixed: nothing said what was on during the drive to a mission's start, and a kebab ring on the way took the car (F, 27 December)
- fixed: Kebabulo's owed call could ring during that drive, and a friend's call could cover the pub's GO IN button just after the arrival

## Evidence
- Owner: the director's `awaited` (`activities.gd`); `taken_way.gd` answers it for main.gd's `quest_pin` with `taken`, which START on the map (`play_start.gd`) sets. A plain SHOW ON MAP pin holds nothing.
- Arrival starts the quiet time as the end of a run does (`messages.gd` `finished`): calls wait 45 s, the place's own start does not.
- Guards: `check_quest_lines.gd` (plain pin free, taken pin holds, its line, in the air, ✕, arrival, a taken counter alone lit), `check_tajny.gd` (the owed call waits).
- Played (cloud, no saves, `taken` set by hand as START will): 193 s on the way to THE TAPCZAN with no offer, none in the 20 s after the arrival, ✕ twice called it off.
