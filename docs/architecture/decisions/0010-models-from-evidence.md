# ADR-0010: A building is built from evidence: shape from 3D, a night photo, a street photo per side

- Status: accepted
- Date: 2026-12-06
- PRs: #1408 (S7), the shape rule S5 and night rule S6 (2026-11-28/29), the facade kit #726
- Area: pipeline
- Owner: tools/check_spec.py, the model-from-photos skill, docs/design/facade-kit.md
- Guards: `check_spec.py` rules S5 (Massing: `3D check` line and volumes table), S6 (Night: photo, family, profile, light elements), S7 (Facade: sides table; every hero side has a street-level photo under `refs/`); legacy lists `tools/spec_sides_legacy.txt` and the S5/S6 ones only shrink (`--changed` fails a touched spec still listed); `tools/refs_compare.py KEY --sides`

## Context
Models from memory or from the 3D view alone went wrong in ways the builder's own sheet did not
show: Teatr Wielki's first rebuild (5 Dec) gave its Plac Piłsudskiego side a plain wall instead of
six groups of giant columns, because the photo downloads were blocked, the brief said "model from
the 3D views", 3D Tiles blur columns, and the builder scored its own work.

## Decision
For a building modelled by hand, new or refit. An ordinary house dressed by a rule, a kit or data keeps its measured map shape (since 2027-01-01).
- Shape first, from 3D (ADR-0009): storeys, setbacks, roofs and which parts are a neighbour's.
- Night: the spec names the night photo and the light elements.
- Every side a street or square sees has a street-level photo before the brief; hero sides
  cannot use a 3D render or `none`. Briefs never describe a facade from memory.
- A reviewer who did not build it compares photo and model side by side.
- Exception (F, 2026-12-06): where 3D Tiles are outdated or missing and a building was already
  built from photos, it is tagged "built from photos, no usable tiles" in the model tracker and not
  rebuilt for shape.

## Consequences
- A PR touching an old spec adds its sides table and takes it off the legacy list.
- More photo fetching per building (Street View inside the ~300/day cap, Mapillary, Panoramax).

## Revisit when
A building lane keeps hitting legacy lists for specs it did not mean to change.

## History
- 2026-11-28: S5. 2026-11-29: S6. 2026-12-06: S7 (#1408); written (backfilled).
- 2027-01-01: scope narrowed to modelled buildings (F, 2026-12-31: work on what is seen and rework more of the city instead of each house in depth; `docs/design/street-rounds.md`).
