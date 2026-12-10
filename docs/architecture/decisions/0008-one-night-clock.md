# ADR-0008: The night has one clock and one table of numbers; layers read, never copy

- Status: accepted
- Date: 2026-11-30
- PRs: #1239, #1245, #1251, #1255
- Area: graphics
- Owner: game/scripts/time_of_day.gd (sole writer of the shader globals), game/scripts/night_look.gd (the numbers), docs/architecture/night.md
- Guards: verify step `nightsync` (check_night_sync.gd, no exceptions left)

## Context
The 2026-11-30 night audit found the clock and the four shader globals had one writer, but layers
below copied numbers: `map_edge.gdshader` windows ignored `night_share`, the facade sheets' dusk row
pinned Evening shares, the night sky colour was copied into `building.gdshader`, and the Evening
base sat in three places unchecked. A director object was considered and rejected as heavier than
the problem.

## Decision
- `time_of_day.gd` alone writes the night globals (`night_share`, `night_hours`, `night_sky`).
- `night_look.gd` holds the phases and their numbers; scripts ask `tod.lit()` / `tod.is_night()`.
- Shader lamp constants may exist only where they equal `NightLook`'s (`nightsync` compares them).
- A fixed look pins its own phase; `--night-phase=NAME` pins any for sheets and tests.
- No NightLightDirector.

## Consequences
- A new lit thing reads a global or asks the clock; a copied number that differs from `NightLook` fails `nightsync`.
- Neon and LED screens have no hours (stay on); map-edge windows follow homes (F's defaults).

## Revisit when
Lights need per-building schedules the phases cannot express.

## History
- 2026-11-30: four audit PRs merged.
- 2026-12-06: written (backfilled).
