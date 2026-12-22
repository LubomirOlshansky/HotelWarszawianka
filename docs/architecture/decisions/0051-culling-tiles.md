# ADR-0051: The city is cut into 128 m tiles and 256 m batches, and its meshes share their corners

- Status: accepted
- Date: 2026-12-22
- PRs: #NNNN
- Area: performance
- Owner: game/scripts/chunked_surface.gd (TILE), game/scripts/map_builder.gd (INSTANCE_CELL), game/scripts/places.gd (CELL)
- Guards: sectorweight, streaming, sectororder, hud

## Context

Loop 2b made the tiles 256 m and the instance batches 512 m because draw calls, not triangles, set
the iPhone's frame time. That was measured under Xcode's Metal validation, which made a draw cost
about 7 µs; without it a draw is about 1 µs (docs/design/graphics.md). Since then the map has grown
many times over and the houses, trees and squares have gained detail, but the driving view is
still 40 to 80 m tall. A count of every batch in the view (Centrum, High, day) found 1.88 million
triangles a frame in all passes, of which about 9 % of the main pass was in the picture. The house
tiles alone sent 0.43 M triangles to the main pass and 0.58 M to the shadow map with 1 % visible.
Two batches covered the whole map and were never culled: the minimap (0.23 M) and the traffic
signals' lamps (0.04 M). Phones pay for triangles too: a cheaper tree shadow alone gave the
iPhone 11 two frames a second at Ultra.

A model over 300 random street spots gave the sizes. Going from 256 to 128 m tiles cuts the house and
ground triangles to about half for some 15 more draws, if blocks of at most 10,000 triangles stay
whole (cutting those too doubles the meshes to save 3 % more); 64 m tiles add over 80. Instances gain most from 512 to 256 m.

## Decision

- Houses, landmarks and ground: 128 m tiles; a 256 m block of at most LIGHT triangles stays one
  mesh. Equal corners are stored once (indexed meshes).
- Trees, lamps, parked cars: 256 m cells when a sector's batch holds more than INSTANCE_SPLIT
  triangles; a lighter batch stays whole. The places' dressing: 256 m cells.
- A batch that covers the whole map is split by area, or cut round the car as the minimap is.
- The fence panels stay one batch a sector: `barrier_cull.gd` already trims them.

## Consequences

MEASURED

More nodes and saved pieces a sector (tools/sector_weight.json is recorded again), and a sector loads
over a few more frames because its pieces go in one a frame.

## Revisit when

A phone bench shows the added draws cost more than the triangles saved, or the default view changes
from 40 to 80 m.

## History

- 2026-12-22: first version. Replaces loop 2b's 256 m tiles and 512 m batches.
