# ADR-0018: Ground heights have one owner; every height store is saved, and reading never writes

- Status: accepted
- Date: 2026-12-04
- PRs: #1309 (walk check), #1314 (saved stores), #1320 (seams), #1332 (levels and lids)
- Area: map
- Owner: game/scripts/map_builder.gd (height stores, `deck_height`), docs/design/heights.md
- Guards: the 0.5 m walk check (FALL, HIDDEN, LEVEL, CROSS, PROBE, PATHS and NAN at 0); check_height_threads; check_drape (CI "map (drape and ground)")

## Context
Heights were the most repeated bug class: 74 commits about decks, ramps, tunnels, cuttings and
sunken floors. A height was computed from rules at the moment it was asked, by whoever asked,
from about ten stores; the phone rebuilt some stores at launch (7 m differences from the Mac, #824)
and a reader wrote shared state (the NaN car, #880).

## Decision
- Every height store is saved in the prebuilt index and made at setup; no height read writes.
- Bake seams join the pieces of one level (deck groups `dk`); lanes and road guards read road and
  tram pieces first (`deck_height(..., lanes=true)`), falling back to every piece of the group
  when it has none.
- Portal lids are levels kept in the seam store (`HEIGHTS_VERSION` 3).
- Phase 2 (proposed, not decided): level tags on every road and path, and new sunken or raised
  places as data in the stores instead of new branches in `terrain_height`.

## Consequences
- After a change to the stores the derived index needs a re-bake before a store build.
- Phase 2 (SAG 1,381, HOLE 438, GRADE 102 cells on main, 2026-12-04) waits for F's go.

## Revisit when
Phase 2 is released, or the map moves off `centrum.json` (TD-25).

## History
- 2026-12-03: design approved by F (phase 1). 2026-12-04: phase 1 merged. 2026-12-06: written.
