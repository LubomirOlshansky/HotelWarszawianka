## Backlog
- found: the windows past the map edge ignore the night clock: map_edge.gdshader lights 42 % of them whenever the lights are on, also at 03:00 when the city shows 6 % of homes (night system audit PR 3)
- found: the dusk row of every facade sheet is not the game's dusk: a fixed look pins the Evening shares (offices 30 %, homes 55 %), the game's dusk is phase 0 (offices 60 %, homes 35 %) (night system audit PR 4)
- found: #1238 copies the Night look's sky colour into building.gdshader as vec3(0.12, 0.13, 0.32); it drifts the day a grade gives the night its own sky (night system audit PR 2, a night_sky global)
- found: the Evening base lives in three code places (NIGHT_PHASES[1], building.gdshader's HOUR_SHARE divisors, the night_share default in project.godot and time_of_day.gd); check_night_sync now holds them equal until PR 2 replaces them with a night_hours global
- found: the audit's drift risks 5 to 9 (phase numbers in closeups.sh, six answers to "is it night", two "how dark" scalars, five lamp colour constants in three files, neon and screens without hours) are tracked in docs/architecture/night.md section 4

## Roadmap
- added: "Night lighting: one table of numbers and shared globals (PRs 2 to 4 of the night system audit)"
