# ADR-0052: The city is cut into 128 m tiles and 256 m batches, and its meshes share their corners

- Status: accepted
- Date: 2026-12-22
- PRs: #1881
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

Nine fixed cameras, High, summer, clear, no traffic, the prebuilt city, all passes (cloud, 1266x585).
The city's pixels are the same before and after; only the radio's cards differ.

| View (its height) | Draws by day | Triangles by day, thousand | by night |
| --- | --- | --- | --- |
| Centrum, 40 m | 139 to 159 | 1791 to 911 (-49 %) | 1083 to 471 (-57 %) |
| Centrum, 80 m | 160 to 199 | 1953 to 1203 (-38 %) | 1099 to 614 (-44 %) |
| Old Town, 80 m | 144 to 155 | 1112 to 541 (-51 %) | 692 to 254 (-63 %) |
| Spawn, 80 m | 109 to 140 | 1281 to 872 (-32 %) | 849 to 429 (-49 %) |
| River, 80 m | 101 to 117 | 680 to 325 (-52 %) | 463 to 176 (-62 %) |
| River, 220 m | 135 to 196 | 1135 to 778 (-31 %) | 829 to 448 (-46 %) |
| Helicopter over Praga, 150 m | 135 to 170 | 991 to 601 (-39 %) | 703 to 339 (-52 %) |
| Centrum, 220 m | 207 to 306 | 2909 to 2008 (-31 %) | 1748 to 1044 (-40 %) |
| Mokotów, 80 m | 143 to 157 | 787 to 398 (-49 %) | 595 to 260 (-56 %) |

The phones' gain is not measured yet: phone check 23zzoffscreen1.

A sector has 45 % more saved pieces, but smaller ones (the 95th centile 272 to 156 KB;
tools/sector_weight.json is recorded again). The streamer loads two a frame instead of one, and six
instead of four while a sector in the view is missing, so a load takes about as many frames as before.
Building the sectors takes 7 % longer (the cloud bake, 1,374 to 1,476 s).

## Revisit when

A phone bench shows the added draws cost more than the triangles saved, or the default view changes
from 40 to 80 m.

## History

- 2026-12-22: first version. Replaces loop 2b's 256 m tiles and 512 m batches.
