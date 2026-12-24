- Roads look calmer and more real: no white line along the kerbs, faint wheel tracks in the lanes and a dark strip of dirt by the kerb.
- Tram beds and grass strips no longer spill over the road, for example on Marszałkowska by Ogród Saski and on Królewska.

## Backlog
- fixed: Marszałkowska by Ogród Saski (-1113, -263), the brown wedge of tram bed over the third lane
- found: most broken markings lie where a street's lane count changes between two OSM ways (59 % of about 340 places); the kerb, asphalt and lines there need one shared edge
- fixed: old Adrenos (Nothing Phone) draw the new wheel-track and gutter strips as plain road; `check_shader_budget` fails when a ground shader does not know a layer the builder lays
- found: Prosta (-2059, 205), the kerb runs inside the tram bed, 1.5 m from the asphalt

## Evidence
Cloud probe at Marszałkowska (-1113, -263), 1266x585, High, prebuilt city, old map and new map in turn:

| | old | new |
| --- | --- | --- |
| draw calls, default view / zoomed out | 154 / 284 | 154 / 283 |
| triangles, all passes | 0.38 M / 1.24 M | 0.38 M / 1.24 M |
| 3D view, software renderer (two runs) | 240.5, 226.2 ms | 232.1, 223.0 ms |

Only a phone can show the real frame time: phone check `24zzroads1`.
