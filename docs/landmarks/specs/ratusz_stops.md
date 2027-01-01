# Metro Ratusz-Arsenał tram stops (site `ratusz_stops`)

The platforms are on al. Solidarności east of Andersa at (-1480.5, -1170.0)
and (-1488.1, -1188.9), and along Andersa at (-1586.5, -1202.7) and
(-1616.0, -1264.7). The shelters open towards the boarding edges.
References are F's 2026 photo brief, the [Solidarności platforms gallery][vaults],
and the [2026 Andersa stop photo][andersa]. Photo filenames below identify the
local reference locations for the linked galleries.

## 1. Identity

- Two long canopies curl from the road-side steel parapet towards the tracks.
- White ribs at 4 m centres, three purlins, pale glass bands and a thicker frame at each end.
- Two short tilted glass shelters on Andersa with slender steel posts and raised name fascias.
- The platforms keep their pale floor, yellow tactile line, and clear metro stair approaches.

## 2. Massing

3D check: refs/ratusz_solidarnosci/3dtiles/ratusz_solidarnosci_top.png 2027-01-01; true-scale frames refs/m_rat_top, m_rat_n, m_rat_s, m_and_top and m_and_e; the slabs, the curved glass section and the taper agree, the start and length of the roofs do not (an earlier version of this line said they did, from looking only). Measured by laying the map outlines and a metre scale over straight-down and 20° views, to about 0.5 m in plan and 1 m in height; heights are over the street in front.

| Volume | Map | 3D view | Verdict |
| --- | --- | --- | --- |
| South vault, by the office block | Starts at (-1498.6, -1166.8) | About 43.5 m long, from (-1513.5, -1155.4) to (-1473.7, -1173.2): it begins at the west end of the slab, over the stair landing. 4.6 m wide there, 2.9 m in the middle, to a point; crest 4 to 4.5 m over the street | differs: ours is 60 m long and 3.6 m over the slab, begins about 18 m too far east (to keep the stairwell clear) and runs about 34 m past the real east end |
| North vault, by the car lanes | Starts at (-1498.3, -1177.5) | About 44 m long, from (-1521.4, -1169.2) to (-1484.3, -1192.6), again from the west end of the slab; 4.4 m wide, crest 4 to 4.5 m over the street | differs: ours is 56 m long, begins about 23 m too far east and runs about 36 m past the real east end |
| Andersa roofs | Two long, narrow islands | Small flat shelters about 8 × 2 m: two on the south island, around (-1586.5, -1203.5) and (-1579.7, -1189.5), one on the north island around (-1611.5, -1256) | differs: ours are two 14 × 2.6 m roofs, one on each island, at the right spots but about 6 m too long, and the second southern shelter is missing |

## 3. Facade

| Side | Faces | View | Photo | Hero | Shows |
| --- | --- | --- | --- | --- | --- |
| Boarding edges | Solidarności tracks | 180 | [refs/ratusz_stops/photos/solidarnosci.jpg][vaults] | yes | Open curl over the waiting area, with white ribs across the roof |
| Road side and ends | Solidarności carriageways | 0 | [refs/ratusz_stops/photos/solidarnosci.jpg][vaults] | yes | Low continuous steel base and exposed thick end ribs |
| Flat shelters | Andersa tracks | 45 | [refs/ratusz_stops/photos/andersa_04.jpg][andersa] | yes | Tilted green glass, a glazed back and slim upright supports |

## 4. Roof

Each vault runs east from the clear stair approach. The tip of every rib keeps
at least 0.35 m from the boarding edge. A blue-green band spans the back of the
curve at 2.6–3.2 m. A 0.25 m frosted band starts at 1.4 m. Three purlins,
two longitudinal seams, cross joints at 2 m centres and alternating diagonal
glints describe the open panes. On the narrower Andersa island the 2.6 m roof
has a shallow road-side overhang with its supports inside the platform.
The frosted roof is 0.08 m thick and has pale exposed edges.

## 5. Colour

White-painted steel, brushed aluminium parapets, cool pale glass and charcoal
frames. Amber display strokes and warm ivory stop names.

## 6. Ground

Each shelter stands on the slab's surveyed top, computed from the terrain under
its mapped ring plus its slab height. A pale strip marks the vault's shade.
Collision follows the vault base walls and
the flat shelters' posts. The existing prop exclusion clears the mapped shelters.
The site replaces the generic road-side railings on the four islands.

## 7. Night and hours

Night check: no night photo (warm strips and display colours follow the supplied brief).
Family: neon and letters
Profile: public_dark

| Element | Where | Colour | Hours | Kit call |
| --- | --- | --- | --- | --- |
| edges | Below the vault crown | Warm ivory | All night | `M_NIGHT_LAMP` |
| screen | Suspended under a rib | Amber | All night | `M_NIGHT_LAMP` |
| letters | Raised Andersa fascias | Warm ivory | All night | `kit_letters` |

By day and in rain: white ribs, pale bands and diagonal glints describe the roof while waiting passengers remain visible.

## 8. Detail level and budget

L2. Budget 6,500 triangles in the sector building mesh (exception for four
platforms and 116 m of vaulted shelter under a single site key).

## 9. Parts

| Part | Shape | Size | Position | Material | Feature |
| --- | --- | --- | --- | --- | --- |
| Rib | Capped curved tube | 0.20 m diameter, 4 m pitch | Road wall to free edge | Pale steel | Vault silhouette |
| Glazing | Open panes, frosted bands, seams and glints | 0.03 m seams | Between ribs | Shared roof glass and pale trim | View through shelter |
| Base | Steel panel and two rails | 0.9 m high below the rails | Road side | Brushed aluminium | Road-side screen |
| Flat roof | Shallow tilted slab | 14 × 2.6 m, 0.08 m thick | Andersa islands | Frosted pale green glass | Flat canopy |
| Fixtures | Bench, board, display and bin | Street scale | Under roofs | Steel and lamp finish | Waiting area |

[vaults]: https://fotopolska.eu/Warszawa/b365489,Przystanek_autobusowo-tramwajowy_Metro_Ratusz_Arsenal.html
[andersa]: https://commons.wikimedia.org/wiki/File:2026_Warszawa_przystanek_Metro_Ratusz_Arsena%C5%82_04,_1.jpg
