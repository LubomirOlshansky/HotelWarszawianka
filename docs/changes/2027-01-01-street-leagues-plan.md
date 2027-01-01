## Backlog
- found: closed races: changing the course without leaving the race keeps the old streets shut and the new course without a scene (`closed_race.gd` `_set_grid`, `_close_town`); no player can reach it today, the street leagues' part 1 fixes it
- found: closed races: an unknown course id in `--closed-race=go:course:ID` silently races the Palace loop

## Evidence
Plan and research only, no game change. New tool `game/tools/course_scout.gd` measures a possible race lap, or a sprint from point to point, on the lane graph without the city, with its width.
`godot --headless --path game --script res://tools/course_scout.gd -- --all`
