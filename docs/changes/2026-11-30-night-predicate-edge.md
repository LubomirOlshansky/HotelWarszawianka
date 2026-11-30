- Late at night the blocks beyond the city's edge go dark with the city instead of staying lit.

## Backlog
- fixed: the windows of the blocks past the map edge (map_edge.gdshader) lit 42 % at every hour, also at 03:00; they follow the homes' share of the night clock now (the night_hours global): the same windows in the Evening, fewer at Late and the Dead of night (night system audit PR 3)
- fixed: "is it night" had six copies in the scripts (main.gd's storefronts, event day, night nodes and the ladder's final, police.gd's light bars, rides.gd, rivals.gd), each with its own threshold: they ask time_of_day.gd's lit() and is_night() now (thresholds NightLook.LIT and NightLook.NIGHT), and check_night_sync fails on a new lights_on test, truthiness included (night system audit PR 3)

## Roadmap
- note: nothing ticked; "Night lighting: one table of numbers and shared globals (PRs 2 to 4 of the night system audit)" stays open for PR 4
