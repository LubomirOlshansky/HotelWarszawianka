## Backlog
- fixed: the line in check_closed_race.gd that asks whether a race's street is drawn for the view in use (PR 2141) ran on the Palace loop, which has no street level, so it looked at nothing; it now drives koszyki_loop from behind, from above and from behind again, and fails when it finds no street
