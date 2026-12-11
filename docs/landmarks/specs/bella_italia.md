# Bella Wiślana, the restaurant pavilion and its sand umbrella deck (site `bella_italia`)

Written 2026-12-10 for F's Pawilon Tańca reel (parody of the real restaurant OSM calls `Bella Italia`; the sign and card say BELLA WIŚLANA, the real name is in `brand_denylist.json`). Sources: Cesium 3D Tiles top view and orbits (refs/bella_italia/3dtiles/), Mapillary street photos (refs/bella_italia/street/), the OSM outline (156.2, -1104.7 to 186.5, -1068.7, 46.5 x 7.6 m, h 4.3).

## 1. Identity

- A long, low, dark single-storey pavilion on the lower Vistula boulevard: warm vertical timber battens over a dark grey plinth on the street face, a glazed restaurant front between timber posts on the river face, a dark flat roof with a thin rail and small units.
- At its south-east end a glazed pergola with a white slatted roof.
- Between it and the water a sand deck about 60 x 11 m with eight round white parasols over dark tables and chairs, lounge sofas inboard.
- Name BELLA WIŚLANA on the river fascia, lit at night.

## 2. Massing

3D check: refs/bella_italia/3dtiles/bella_italia_top.png 2026-12-10

Map: the OSM ring `Bella Italia` (one prism, 46.5 x 7.6 m, h 4.3). Scale of the top view 18.3 px/m, checked against the area view (refs/pawilon_scene/area/pawilon_scene_top.png, 4.9 px/m).

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| body | one ring 38.6 + 7.9 m long, 7.6 m wide, h 4.3 (bake box with doors) | dark flat-roofed box about 38.6 m long, roof with two lighter skylight bands and a few units | fixed: prism 38.6 x 7.6 x 4.3 m, dark membrane roof, parapet and rail, two skylights, three units |
| pergola | inside the same ring | white slatted roof over a glazed frame, 7.9 m deep, at the south-east end | fixed: six posts, two beams, nine slats, glazed on three sides |
| sand deck | none (no outline) | sand-coloured rectangle 60 x 11 m, 7 m off the pavilion's river face, one row of eight white parasols | fixed: slab u -34.5..26, v 11.5..22.5 in the pavilion's frame, 8 parasols (the area view's "about a dozen" counts their shadows) |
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

The body sinks 0.4 m under the lowest ground under its ring; the sand slab runs from 0.3 m under the lowest ground to 8 cm over the highest of its corners; every table, chair and sofa stands on the slab, the café sets each on their own `map.terrain_height`. Car collision on the body only.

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

L2. Budget 2950 (measured 2458 +20 %), `check_mesh_quality.gd` `bella_italia`.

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
| deck | box and kerb | 60 x 11 x 0.4 m | v 11.5..22.5 | sand | the sand deck |
| parasols | table, pole, 8-sided canopy, four chairs | 3.8 m across | one row at v 16 | white, dark | eight white parasols |
| sofas | box and back | 2 x 0.8 m | inboard row | dark, pale cushion | lounge seats |
| terrace | café sets | six | before the glass | white | the paving terrace |
| stair | steps, door, bins | 1.6 m wide | north-west end of the street face | grey, blue, green | the stair and bins |

## People

`Landmarks.bella_plan` (shared.gd, in `bulwar_bar_plans` as `bella_italia`) seats guests on the 32 chairs round the parasols, 14 sofa places, the terrace and pergola chairs, one waiter on the terrace; `Crowds.BAR_MAX` gives it 40 figures (the bars' total cap goes 220 to 260 in check_crowds.gd).
