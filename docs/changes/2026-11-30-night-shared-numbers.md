## Backlog
- fixed: the Evening base lived in three places (time_of_day.gd NIGHT_PHASES[1] and its first night_share, building.gdshader's HOUR_SHARE divisors, the project.godot default): one table now (game/scripts/night_look.gd), the shaders read a night_hours global, check_night_sync holds the default to the table (night system audit PR 2)
- fixed: #1238 copied the Night look's sky colour into building.gdshader as a literal: the walls' sky lift reads a night_sky global now, the current grade's Night sky made linear (night system audit PR 2)
- found: the audit's night_amount global ("how dark" in one scalar) is deferred until a shader or script would read it (docs/architecture/night.md section 1)

## Roadmap
- note: nothing ticked; "Night lighting: one table of numbers and shared globals (PRs 2 to 4 of the night system audit)" stays open for PRs 3 and 4
