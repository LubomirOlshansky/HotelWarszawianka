# Bella Wiślana, the restaurant pavilion and its sand umbrella deck (site `bella_italia`)

Written 2026-12-10 for F's Pawilon Tańca reel (parody of the real restaurant OSM calls `Bella Italia`; the sign and card say BELLA WIŚLANA, the real name is in `brand_denylist.json`). Sources: Cesium 3D Tiles top view and orbits (refs/bella_italia/3dtiles/), Mapillary street photos (refs/bella_italia/street/), the OSM outline (156.2, -1104.7 to 186.5, -1068.7, 46.5 x 7.6 m, h 4.3).

## 1. Identity

- A long, low, dark single-storey pavilion on the lower Vistula boulevard: warm vertical timber battens over a dark grey plinth on the street face, a glazed restaurant front between timber posts on the river face, a dark flat roof with a thin rail and small units.
- At its south-east end a glazed pergola with a white slatted roof.
- Between it and the water a sand deck about 65 x 11 m with eight round white parasols over dark tables and chairs, lounge sofas inboard, flat at the promenade's level and ending at the river in a vertical concrete quay wall with a pale coping and the waterfront railing (F's aerial and his circled reel frame, 2026-12-11: ours sloped down into the water).
- North-west of the deck the same quay goes on as a paved strip with hedge beds in rows, sand patches and white shade sails, to the stair at its far end. The wall drops straight into the river along its whole length: no lower quay, walk or ramp under it (F, 2026-12-11, his aerial refs/bella_quay/f_aerial_quay.png and the 3D Tiles renders refs/bella_quay/3dtiles); only the Patton steps south-east of it go down to the water.
- Name BELLA WIŚLANA on the river fascia, lit at night.

## 2. Massing

3D check: refs/bella_italia/3dtiles/bella_italia_top.png 2026-12-10

Map: the OSM ring `Bella Italia` (one prism, 46.5 x 7.6 m, h 4.3). Scale of the top view 18.3 px/m, checked against the area view (refs/pawilon_scene/area/pawilon_scene_top.png, 4.9 px/m).

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| body | one ring 38.6 + 7.9 m long, 7.6 m wide, h 4.3 (bake box with doors) | dark flat-roofed box about 38.6 m long, roof with two lighter skylight bands and a few units | fixed: prism 38.6 x 7.6 x 4.3 m, dark membrane roof, parapet and rail, two skylights, three units |
| pergola | inside the same ring | white slatted roof over a glazed frame, 7.9 m deep, at the south-east end | fixed: six posts, two beams, nine slats, glazed on three sides |
| sand deck | OSM `sand` 262, u -35.1..29.8, v 13.6..24.8 in the pavilion's frame | sand-coloured rectangle about 60 x 11 m, 7 m off the pavilion's river face, one row of eight white parasols, flat, ending in the quay wall | fixed 2026-12-11: OSM's sand on the quay's flat top (SUNKEN `bella_quay_top`, -17.05), 8 parasols 2 m riverwards with it (the area view's "about a dozen" counts their shadows); was a slab over the grid's slope to the water |
| quay | OSM waterfront railing (`lines` 1494) along v 24.2..24.9, OSM's water 3.1 m beyond (a natural bank and footway 6104 between) | one flat top from the Patton steps' end wall to the stair north-west, one vertical concrete wall from the deck straight into the river with a pale coping; the water meets it in a straight line | fixed 2026-12-11: SUNKEN `bella_quay_top` (raised floor over the grid's slope), the site's slab, wall and coping; v7: the lower quay (`bella_quay_low_0..5`) gone, tools/quay_water.py brings OSM's river to the wall's foot (the bank run and footway 6104 out), SUNKEN `quay_water_*` lay the drawn ground at the river's level under it |
| planter strip | OSM `sand` 263-266, playground `surfaces` 613, u 30..144 | paved strip with dark hedge beds in rows, sand patches, white shade sails (F's aerial 2026-12-11) | fixed: fourteen 5 x 2.4 m hedge beds, two shade sails; the sand and playground are OSM's on the quay |
| barges off the steps | OSM boat `Marina Warszawa` (u -51..-11 of the steps' frame), the NOWA FALKA barge (site `barka_nowa_falka`) | no barge in F's 2026 aerial nor in the 3D Tiles | not ours: both taken off the river (river.gd BARGE_GONE, shared.gd BBC_GONE) |
| terrace | none | white-chaired tables on the paving before the glass | fixed: six café sets |
| roof dish and tiny roof parasol | none | one small white round item on the roof | differs: left out (too small to read) |
| stair and bins | none | steps up to a door at the north-west end of the street face, blue and green bins | fixed: four steps, a door, five bins |
| Pawilon Tańca, Palomka, Nowa Falka barge | other sites | white box top left, sails, a black barge in the river | not ours: other sites |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| river face | NE, to the sand deck and the river | 135 | refs/bella_italia/street/map_1255834256415306.jpg | yes | timber posts about every 2.5 m between large lit panes over a dark plinth, deep dark fascia, the glazed pergola at the south-east end |
| street face | SW, to the lower boulevard's path | 315 | refs/bella_italia/street/map_154292593311569.jpg | yes | warm vertical battens (about 28 cm wide, 56 cm step) on dark, grey plinth, glass band under the roof, steps and bins at the north-west end |
| north-west end | NW | 225 | refs/bella_italia/street/map_358203807373659.jpg | no | battens, steps to a door |
| south-east end | SE | 45 | refs/bella_italia/street/map_455618870532660.jpg | no | the glazed pergola, timber posts, white chairs inside, a curved roof rail |

River face: `kit_shop_band` (step 2.5) with `kit_lesenes` in timber on the bay lines, two `kit_door`, plinth `kit_ledge`, fascia quad and `kit_letters`. Street face: batten quads, glass band. No casements: the glass is shopfront glass.

## 4. Roof

Read from bella_italia_top.png: dark membrane (`#2c3034`), 0.3 m parapet with a rail, two glass skylights (4.8 m and 5.2 m long), three small plant boxes; the pergola's roof is nine white slats across the width on two dark beams.

## 5. Colour and material

Wall and fascia `#3a2f29`, battens and posts `#a9693a` (accent), plinth `#3d4147`, glass `PAL_GLASS_DARK` (frames: dark timber `#4a3a30`), roof `#2c3034`, slats `#ece8dc`, parasols `#f1eee4`, sand `BBC_SAND`, chairs `#3a3029`. M_STONE, M_PAVILION (glass), M_LAMP (letters).

## 6. Ground

The body sinks 0.4 m under the lowest ground under its ring. The quay (2026-12-11): map_builder SUNKEN `bella_quay_top` is a raised floor (`raise`): `terrain_height` is -17.05 over the whole top, where the 10 m grid sloped 4-5 m into the water over its last 5 m; the drawn ground stays the grid's under the site's slab (no sub-cells). The slab's paving lies 2 cm under the floor so OSM's sand, paths and playground lie on it; its wall runs 0.05 m riverwards of OSM's waterfront railing straight down under the river's floor at its foot (v7, F 2026-12-11: no lower quay). tools/quay_water.py (a stamped post-pass) moves OSM's riverbank from 3.1 m off the wall to the wall's foot (and 0.4 m off the Patton steps' bottom tread to the tread), cuts the natural bank run and footway 6104 out of the strip and lays a quay run (`shore` q: the shore's collider, no granite edge) along the wall; SUNKEN `quay_water_0..8` (-23.13, the median of the grid's river nodes here, sub 5 in ~30 m pieces, 13 m out from the deck and 15-20 m from the steps, to where the grid is at the river's level) lay the drawn ground, and the water on it, flat to the wall, so the water meets the wall and the bottom tread in a straight line (the 10 m grid's bank had stood up to 5.4 m out of the water there). Tables, chairs and sofas stand on the sand (floor + 3 cm), the café sets each on their own `map.terrain_height`. Car collision on the body only; OSM's railing closes the quay's edge. Guard: game/tools/check_quay_walls.gd (waterfront railing on a slope: 763 m before, 583 m after over the map; part 2, the river floors at the wall's foot: the drawn ground over the river's level 11,374 of 15,415 samples before, 0 after, and OSM's water at the wall's whole 246 m).

## 7. Night and hours

Night check: refs/bella_italia/night/bella_italia_night_1.jpg 2026-08-26

Family: screens and shop glass

Profile: retail_podium

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | the river face's glass bays and the pergola glass | warm white | dusk to 01:00 | `kit_shop_band` (M_PAVILION) |
| letters | BELLA WIŚLANA on the river fascia | cream | dusk to 01:00 | `kit_letters(..., M_LAMP)` |

By day and in rain: the battens go gold on the street face at low sun from the south-west; the glass mirrors the sky; the sand reads as a pale strip beside the river. Nothing else in the photos is lit (no festoons seen), so none are built.

## 8. Detail level and budget

L2. Budget 2950 (measured 2458 +20 %; 2887 with the quay, its wall, the planter strip and the sails, 2026-12-11), `check_mesh_quality.gd` `bella_italia`.

```sh
python3 -I tools/facade_budget.py shop_band:4:6 --base=1500 --budget=3000
```

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| body | prism | 38.6 x 7.6 x 4.3 m | the ring's north-west part | M_STONE dark timber | the dark pavilion |
| river_front | `kit_shop_band` + `kit_lesenes` + `kit_door` | 38 x 2.4 m | river face | M_PAVILION, timber | the glazed restaurant front |
| sign | `kit_letters` | 0.62 m letters | fascia | M_LAMP cream | BELLA WIŚLANA |
| battens | quads | 69 x 2.65 m | street face | M_STONE warm timber | the batten wall |
| roof | rail, skylights, units | 38 x 7.6 m | roof | M_STONE, M_PAVILION | dark roof with units |
| pergola | posts, beams, slats, `kit_shop_band` | 7.9 x 7.6 m | south-east end | timber, white, glass | the glazed pergola |
| deck | OSM sand on the quay, timber edging on three sides | 65 x 11 m | u -35.1..29.8, v 13.6..24.8 | sand, dark timber | the sand deck |
| quay | slab top, wall, coping | 180 x 13 m, wall 6.2 m (to under the water) | SUNKEN `bella_quay_top`, `quay_water_*` at its foot | M_STONE light paving, grey concrete, pale coping | the flat quay ending in a vertical wall into the river |
| beds | box and hedge | 5 x 2.4 x 1.05 m, fourteen | the planter strip, u 34..97 | concrete, dark green | the hedge beds |
| sails | three posts, one triangle | about 6 x 4 m, two | u 41..47, 60..68 | grey posts, white | the shade sails |
| parasols | table, pole, 8-sided canopy, four chairs | 3.8 m across | one row at v 18 | white, dark | eight white parasols |
| sofas | box and back | 2 x 0.8 m | inboard row | dark, pale cushion | lounge seats |
| terrace | café sets | six | before the glass | white | the paving terrace |
| stair | steps, door, bins | 1.6 m wide | north-west end of the street face | grey, blue, green | the stair and bins |

## People

`Landmarks.bella_plan` (shared.gd, in `bulwar_bar_plans` as `bella_italia`) seats guests on the 32 chairs round the parasols, 14 sofa places, the terrace and pergola chairs, one waiter on the terrace; `Crowds.BAR_MAX` gives it 40 figures (the bars' total cap goes 220 to 260 in check_crowds.gd).
