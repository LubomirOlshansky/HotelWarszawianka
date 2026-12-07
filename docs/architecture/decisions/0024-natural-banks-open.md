# ADR-0024: Natural banks have no wall; the water stops the car, sinks it and tows it back

- Status: proposed (lands with #1376)
- Date: 2026-12-05
- PRs: #1376
- Area: gameplay
- Owner: game/scripts/map_builder.gd (`_build_shore`, `natural_bank`, `beach_spot`), game/scripts/car.gd (`_float`, `drowned`), game/scripts/main.gd (`_water_tow_spot`, `TOW_DELAY`)
- Guards: check_water (fails when under half the natural banks' probed edge is open, and on any other gap, wet tow or ram), check_colliders (no `none: water` allowance: an invisible bank wall is a finding), check_landmarks (car rays skip steps over the water, at least one stopped ray), verify step `beach`

## Context
Every shore run had a 3 m collider, natural ones too, with nothing drawn on a natural bank: an
invisible wall at the foam line on 3.2 km of beaches and 11.6 km of green banks. F (2026-12-05,
at the Falka beach): the car should be able to drive in, drown and come back.

## Decision
- A natural bank run (bake_banks.py kind 1 sand, 2 green) gets no collider. Built runs (the
  granite edge), the fountains and the gaps by bridge decks keep theirs.
- In the water the car bobs FLOAT_S (0.5 s), then sinks DROWN (2 m) over DROWN_S (1.2 s) out of
  sight; the tow comes at TOW_DELAY (2.1 s).
- The tow goes to a lane within 80 m; else back on the natural bank it went in from
  (`beach_spot`, 8 m inland, facing inland); else the nearest junction. Never into the shallows.
- The natural runs are kept in the map node (`_natural_runs`, `@export_storage`) so the prebuilt
  city answers the same.

## Consequences
- A wall-count check must not count the bank as a site's wall (check_landmarks' `wet` rays).
- Traffic, rivals and trams keep to the lane graph and never reach a bank (check_water part 3);
  boats are kept off by the shore field, not by these walls.

## Revisit when
Playtests show players falling in by accident often enough to want a visible low edge on a beach.

## History
- 2026-12-05: written with #1376.
