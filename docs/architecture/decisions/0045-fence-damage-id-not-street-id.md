# ADR-0045: A fence's damage id is its own geometry digest, never the street id

- Status: proposed (lands with #1748)
- Date: 2026-12-20
- PRs: #1748
- Area: city
- Owner: `game/scripts/city_barriers.gd` (`damage_id`, `barrier_id`)
- Guards: `check_soft_things` T2/T4 (same-centroid lines break and repair apart), `check_panel_states` (a same-centroid line stays broken through a reload), `check_barrier_look` 6 (damage ids round to cm and tell kind and point order apart); the map census in `check_soft_things` fails on a duplicate damage id

## Context
Break memory (`soft_things.gd`), the panel metadata and the repairs (`panel_states.gd`) were keyed by `barrier_id`: the kind plus the line's centroid rounded to 2 m, which street passes and overrides use to name a line. On the 20 Dec map 180 soft lines shared 70 such ids, so smashing one fence could skip the cost of, break the look of, or repair a neighbour (Astra fence review F02).

## Decision
Two ids, two jobs. `damage_id(kind, flat)` (sha256 of the kind and the ordered centimetre points) is the only key for anything about a line's state: break memory, `broke`/`repaired` signals, panel metadata `ids`, repairs. `barrier_id` stays the street id for `road_objects.json` overrides and hard lines, wall marks and appearance seeds (panel tiles carry it as `style_ids` for the fallen pose's hash). Never key state by `barrier_id`, and never write `damage_id` into hand-kept data.

## Consequences
Prebuilt sectors carry the new ids: a change of the id rule needs a re-bake of the city (`check_map_data --fresh` sees it). Ids are 64 hex characters (sectors about 0.6 MB larger in all, 242.2 MB). A line whose points move gets a new damage id, which only matters for the session's break memory.

## Revisit when
Lines get a stable id from the bake itself (a persistent per-line id in `centrum.json`).

## History
- 2026-12-20: written with #1748 (fence plan PR 1).
