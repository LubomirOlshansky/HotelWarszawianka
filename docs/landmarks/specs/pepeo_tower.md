# PEPEO ŻUBR bank tower (Grzybowska 53/57): spec

**Identity pin.** The former Bank Pekao head office ("Pekao Tower" in the map), Grzybowska 53/57, Wola, beside the Norblin works. Game footprint x `-2450..-2384`, z `-25..23` (landmark outline "Pekao Tower" in `game/map/centrum.json`). Grzybowska is its north edge; the block turns about 14 degrees. Site key `pepeo_tower`, found by the TOWERS table in `game/scripts/landmarks.gd`, built by `_build_pepeo_tower` in `game/scripts/landmarks/pepeo_tower.gd`. Gathered 2026-12-22: 3D view from five headings, Mapillary and Street View of the street sides. F's words (2026-12-22, translated): "this pyramid looks odd too, things stick out at its side, fix the shape; the strange blue growths at the side, make it look like in life."

The real tower's demolition began at the end of November 2026. The game shows it as it stood before.

## 1. Identity

1. **A pale stone shaft in stripes**: a full-width green ribbon of windows on every floor between equal bands of stone, 14 rows, then three thin window lines in a plain stone top.
2. **The stepped top**: the west face is one plane to the roof; the east side steps in twice (58, 67.5, 75.5 m); a smaller stone box stands on it with the bank's name in two lines on every side.
3. **The green glass side**: the whole east face up to 58 m is a fine pale grid over dark green glass, 3.4 m deep, seen edge-on from the south and north.
4. **The dark stone strip** up the middle of the west face, from the wing roofs to just under the lowest thin window line.
5. **The terraced stone base**: a two-storey stone wing, two higher wings with a turquoise court between, and a leaning hood with a metal roof and dark louvres over the west front; dark polished stone at the street corner with five tall slits.
6. **The bison**: its outline in dark blue on the west edge of the crown.

## 2. Massing

Local plan: u metres east along Grzybowska from the outline's north-west corner, v metres south.

3D check: refs/pekao_tower/3dtiles/pekao_tower_h105.png 2026-12-22 (also `_h000`, `_h015`, `_h195`, `_h285`; top view `pekao_tower_top.png`). Heights were read by fitting the camera of `_h015` to the mapped plan: roof edges at 58, 67 and 75.5 m, crown 82 m, floors 3.44 m; the old street block's measured top (82.2 m) agrees. The map's part heights (66, 73, 80, 85 m) are storey guesses and are not used.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Base, u 0..61, v 0..33 | one block, h 17.5 m | two-storey wing at 11.4 m with a street corner at 14.9 m, terraces, open court | fixed: built as separate terraces |
| North and south wings, u 8.5..28 | not mapped | two wings at 18.3 m running west from the shaft, turquoise gallery between | fixed: added |
| Hood, u 2..12, v 8..19 | not mapped | leaning stone front to 20 m, metal roof falling to the court | fixed: added |
| Round-cornered room, u 19.5..30.5, v 26.5..33 | not mapped | 15 m, quarter-round window, planter | fixed: added |
| Shaft, u 28..52.7, v 0.5..26.5 | 16.5 to 73 m | 67.5 m, then u 28..49.6 to 75.5 m | fixed: heights from the 3D view |
| East glass side, u 52.7..56.1 | 16.5 to 66 m, `#2c4c50` | green glass grid to 58 m, down to the ground on Grzybowska | fixed: height |
| Crown, u 31.3..46.4, v 3..23 | 80 to 85 m | 75.5 to 82.2 m, open plant deck inside a parapet | fixed: heights, open deck |

## 3. Facade, base to top

- **North, Grzybowska**: dark polished stone corner (to 6 m here, 9.8 m on the west face) under pale panels; a pale curved canopy at 5.6 m; glazing set back 3 m behind slim stone piers under a plain stone band (8 to 11.4 m); two window rows run the length of the wing and the shaft; a stone pier, the end of the green glass down to the pavement, a dark stone corner.
- **West**: five tall slits in the dark corner, dark cap line; two window rows with three slits between; the hood; above it the shaft with the dark strip, 12 rows either side, two full thin lines and a third over the south half only.
- **South**: the low wing with two rows and four slits, the round-cornered room, the south wing's row; the shaft's 14 rows; under it two broken rows, a garage door, dark plinth to the east.
- **East**: low stone podium with one window row; the green grid; one window row over its roof, a thin line in two pieces, then one short thin line on the step above.

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| north | Grzybowska | 180 | refs/pekao_tower/3dtiles/pekao_tower_h195.png, refs/pekao_tower/street/map_168541385149489.jpg | yes | dark street corner, curved canopy, piers under a stone band, window rows, green glass edge |
| west | the side street towards Norblin | 270 | refs/pekao_tower/street/map_477157210251733.jpg, refs/pekao_tower/3dtiles/pekao_tower_h105.png | yes | dark strip in the striped shaft, leaning hood with louvres, two-storey stone wing, name and bison |
| south | the yards behind | 0 | refs/pekao_tower/streetview/MzixJoIJ245x9KlmweqgSQ_h024.jpg, refs/pekao_tower/3dtiles/pekao_tower_h015.png | yes | 14 green ribbons, stepped east side, round-cornered room, garage door |
| east | the green towards Żelazna | 90 | refs/pekao_tower/3dtiles/pekao_tower_h285.png, refs/pekao_tower/streetview/CAoSF0NJSE0wb2dLRUlDQWdJRE9zN0tRMEFF_h242.jpg | yes | green glass grid, two steps above it, low stone podium |

## 4. Roof

Flat grey-brown roofs with a pale coping. The crown is a parapet box round a sunken deck with four plant boxes. The hood's metal roof has standing seams.

## 5. Colour and material

| Part | Colour | Material code |
| --- | --- | --- |
| Stone | `#cdd2d5` (the warm sun turns it cream), crown and panels `#c3c7c8` | `M_STONE` |
| Dark polished stone | `#4b4a45` | `M_STONE` |
| Windows | reads as green `#2f7067`; pane colour `#12d69c` because `M_PANE` keeps a seventh of it | `M_PANE` (`kit_ribbon`) |
| East glass and its grid | `#3f9a80`, lines `#b4d6c8` | `skin_use(S_DARK, Use.OFFICE)`, `M_STONE` |
| Court | `#7cc6bf` | `M_STONE` |
| Name and bison | `#2c3f86` | `M_LAMP` |

All of it merges into the shared building mesh.

## 6. Ground

Stands on the map's ground (`_ground_under`), colliders on the mapped outline. The pavement stays the map's.

## 7. Night and hours

Night check: no night photo (none among the Mapillary, Street View and web results searched 2026-12-22), family default.

Family: office tower
Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| edges | every window row, office floors, a floor at a time | cool white (`#cfe4ff`) | dusk to midnight, a few late | `kit_use(Use.OFFICE)` |
| lobby | entrance under the shaft on Grzybowska | warm (`#ffe2b0`) | dusk to dawn | `kit_curtain` display bays |
| letters | name on all sides of the crown, bison on its west edge | dark blue (`#2c3f86`) | all night | `kit_letters` with `M_LAMP` |
| aviation | two crown corners | red (`#ff2832`) | all night | `kit_aviation` |

By day and in rain: the low western sun warms the stone and leaves the green ribbons dark; the wet pavement of Grzybowska takes the lobby's warm light.

## 8. Detail level and budget

L2, 3000 triangles (measured 2917), +0 draw calls. The street block `238169923` that stood here is dropped (`LM_BLOCKS`).

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| base | terraced stone blocks, dark corners, canopy, piers | 61 x 33 m, 11.4 to 14.9 m | whole outline | `M_STONE`, `M_PANE` | 5 |
| wings | two wings, court, hood, round-cornered room | 11.4 to 20 m | u 0..31 | `M_STONE`, `M_PANE` | 5 |
| shaft | two stone blocks with ribbons and the dark strip | 24.7 x 26 m, to 75.5 m | u 28..52.7 | `M_STONE`, `M_PANE` | 1, 2, 4 |
| glass side | glass slab with a drawn grid | 3.4 x 26 m, to 58 m | u 52.7..56.1 | `M_SKIN` | 3 |
| crown | parapet box, plant, name, bison | 15 x 20 m, to 82.2 m | u 31.3..46.4 | `M_STONE`, `M_LAMP` | 2, 6 |
