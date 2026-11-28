- New buildings get windows that read as windows: a frame in the building's own colour, glazing bars, a shaded lip, real bay rhythm, balconies and loggias, and flats that light up together at night.

## Backlog
- fixed: windows of code-built buildings read as flat dark stamps (review docs/design/modelling-review-2026-11-28.md); the kit gets lean parts (`kit_casements`, `kit_rhythm`, `kit_flat`, `kit_shade`, `kit_balcony_run`, `kit_loggia`) at 6 to 20 triangles each, no shader, material or draw-call change
- fixed: 18 private copies of `_xx_front_edge` / `_xx_ccw` in the landmark files: `kit_front_out`, `kit_ccw`, and `check_facade_kit` fails on a new copy
- found: the 18 copies and the box windows of the 27-28 Nov lane buildings are refitted building by building by the lanes (each with its facade sheet)
- found: a shared facade texture atlas stays parked until a phone performance check (it needs a second material path)

## Roadmap
- added: "Landmarks: every new building passes the facade sheet (tools/closeups.sh) against Street View"
