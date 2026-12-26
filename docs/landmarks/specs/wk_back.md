# Zabudowa za blokami przy Wybrzeżu (wk_back_a to wk_back_e)

Five unnamed OSM apartment rings in the background of the Pawilon Tańca reel frame (F, 2026-12-10), behind the already modelled `wk_blocks_a` and `wk_blocks_b` and across Lipowa. Sites: `wk_back_a` ring 6905 (the long new slab beside the Elektrownia Powiśle), `wk_back_b` ring 2302 (the sand-coloured west wing of the courtyard estate), `wk_back_c` ring 2282 (the white five-storey house on Lipowa), `wk_back_d` ring 2280 (the cream corner house with a red hip roof), `wk_back_e` rings 2289 and 2298 (a pale flat-roofed house and a red-roofed one). The frame also shows rings 2301 (the teal `lipowa1a`) and the University Library, already sites; the rings further up and right of the frame (2284, 2291, 2293 and the Dobra row) show only slivers and stay plain blocks.

## 1. Identity

- Background only: the reel camera sees them as a grey and sand-coloured skyline behind the white blocks, so the read is colour and roof line, not detail.
- `wk_back_a`: a long pale slab beside the power station, ribbon windows, flat roof.
- `wk_back_b`: eight storeys of sand-coloured wall with brown frames, flat roof with plant.
- `wk_back_c`: a white block with a dark ground floor on Lipowa.
- `wk_back_d` and `wk_back_e` (part): cream walls under red tiled hip roofs.

## 2. Massing

3D check: refs/wk_back/3dtiles/wk_back_top.png 2026-12-10

Map: `python3 -I tools/massing_parts.py 0,-960,260,-700`; the rings were laid over the 3D top view (scale 3.2 px/m, centre 150,-830) and match the roofs.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| 6905 slab | 8 corners, 97 x 41 m, h 20.8 m (OSM tag only) | long slab beside the power station hall, six floors with a plant roof (concrete frame still open in the tiles) | match: prism to 20.8 m, finished in the pale concrete of the neighbours |
| 2302 west wing | 102 corners, 37 x 105 m, h 24.1 m | L-shaped wing of the estate, eight storeys of sand-coloured wall, low tip toward the teal block | fixed: ring simplified at 0.8 m, one prism to 24.1 m |
| 2282 | 24 corners, 659 m2, h 17.5 m | white L-shaped house on Lipowa, five floors, flat roof, dark ground floor | match |
| 2280 | 18 corners, 425 m2, h 20.8 m | cream block, six floors, red hip roof | fixed: two stepped tile courses over the eaves |
| 2289 | 22 corners, 373 m2, h 20.8 m | pale block with balconies, red hip roof (2026-12-26: the 3D view and LoD2, eave 20.0, ridge 22.5) | fixed: stepped tile courses, one balcony column on each long wall |
| 2298 | 18 corners, 365 m2, h 20.8 m | cream block with a red hip roof | fixed: stepped tile courses |
| 2301, 9739, 2303, 5851 | sites or inside BUW | lipowa1a, wk_blocks_a, wk_blocks_b, the library's garden | not ours: already sites |
| 2284, 2291, 2293, 2294, 2300, 12662 | h 17 to 24 m | Dobra row beyond the frame | not ours: slivers in the frame, left as plain blocks |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| A NE long front | NE | 135 | none (3D Tiles h225 only, a back street the reel sees from the river) | no | six rows of dark ribbon windows on pale concrete, flat roof |
| B Lipowa gable and street faces | SE, NE | 45 | refs/wk_back/street/map_294026258861316.jpg | yes | yellow-sand clinker gable, six floors of balcony bays stacked at the corner, a dark glazed shop floor with a fascia, the next house a white mural gable |
| C Lipowa front | N | 0 | none (3D Tiles h225) | no | white wall, five rows of casements, dark ground floor |
| D and E faces | NE, N | 135 | none (3D Tiles h225) | no | cream wall, six rows of casements, red hip roof (D, E part) |
| all back faces | SW, SE | 315 | none (courtyards and back streets, no street sees them) | no | bare panes in a regular grid |

Hero side: B's Lipowa gable (Mapillary 2020-06-22, CC-BY-SA, refs/wk_back/street/SOURCES.md), the only one a street photo covers; the other four buildings are background with windows only (L2).

Fronts: `kit_ribbon` per floor on A; `kit_casements` on the faces turned to the camera (`out` against the direction to the camera more than -0.35), a `kit_ledge` over the first floor; `kit_panes` on the rest.

## 4. Roof

Read from refs/wk_back/3dtiles/wk_back_top.png: flat grey roofs with plant boxes (A, B, C, E part), red tiled hip roofs (D, E part). Roof detail (2026-12-11, `_wk_scatter` in powisle3.gd): the flat roofs (A, B, C, E part) carry sparse plant on a 9 x 7 m grid along the longest edge, 1.8 m in from the coping (AC units, plant boxes, skylights, vent pipes, overruns, sedum patches); the red hip roofs (D, E part) carry two brick chimneys with pale copings on the ridge cap, as the red roofs in the h225 view do. Triangles: A 1114, B 2938, C 755, D 686, E 1245 (budgets unchanged).

## 5. Colour and material

A wall `#cbc8c0`, slab `#e2e0da`, ribbon frame `#3a4047`. B wall `#dbc78f`, frames `#4a3d33`. C wall `#e6e3da`. D wall `#e2dccb`, tiles `#a34b3e`. E wall `#dcd8cc`. Roof `#6d7176`. All `M_STONE`.

## 6. Ground

Plain pavement and lawn; walls sink 1.2 m under the lowest ground of each ring.

## 7. Night and hours

Night check: no night photo (background housing, none found), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | - | - | - | windows only, lit by `kit_flat(6.0)` |

By day and in rain: grey and sand blocks behind the white riverside blocks, two warm red roofs.

## 8. Detail level and budget

L2 background (window rows only). Budgets: wk_back_a 1160 (measured 964), wk_back_b 3480 (measured 2898), wk_back_c 880 (measured 735), wk_back_d 780 (measured 646), wk_back_e 1470 (measured 1225); each measured +20 %.

```sh
python3 -I tools/facade_budget.py ribbon:6:6 casement:60 panes:30 --base=300 --budget=3480
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| slab | prism, `kit_ribbon` | 97 x 41 m, 20.8 m | ring 6905 | M_STONE | pale ribbon-windowed slab |
| west_wing | prism, `kit_casements` | 37 x 105 m, 24.1 m | ring 2302 | M_STONE | sand wall, eight storeys |
| lipowa_white | prism, `kit_casements` | 659 m2, 17.5 m | ring 2282 | M_STONE | white five-storey house |
| lipowa_red | prism and two tile courses, `kit_casements` | 425 m2, 20.8 m | ring 2280 | M_STONE | red hip roof |
| lipowa_pair | two prisms, one flat, one with tile courses | 373 and 365 m2, 20.8 m | rings 2289 and 2298 | M_STONE | pale house and red-roofed house |

## 10. BUW roof garden (F's request, same change)

Not a spec of its own: `powisle.gd` `_buw_nw_planting` adds shrub clumps (up to 50, 5-sided frustums) and up to 8 small trees (trunk plus two frustums) on the mapped lawn beds of the roof's north-west end, read from refs/buw/3dtiles/buw_top.png (shrub bands along the glass, a handful of small trees on the lawn). Triangles 10495 to 11087; the library's budget goes from 10600 to 11100.
