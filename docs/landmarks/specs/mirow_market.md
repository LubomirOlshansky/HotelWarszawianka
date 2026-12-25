# The market by Hala Mirowska: spec

Site keys `mirow_market` (`_build_mirow_market`: the roofed stalls and the green bazaar) and `mirow_stalls`
(`_build_mirow_stalls`: the tarps between Hala Gwardii and the park), `game/scripts/landmarks/mirowska.gd`, 2026-12-24.

## 1. Identity

1. **Six low stall halls** under cream sheet, with yellowed plastic roof lights over the aisles.
2. **The green bazaar**: sand brick, bright green sheet roofs, two pale glazed vaults down its length.
3. **A double row of tarps** by the park, pink, lilac and green, over crates of fruit.

## 2. Massing

3D check: refs/hm_halls/3dtiles/hm_halls_top.png 2026-12-24

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Six stall halls | boxes with flat roofs | cream sheet at about 4 m, three by two, raised roof lights between | fixed: overhang, seams, lights |
| South hall | one box | an L of cream roofs joined to the bazaar | fixed |
| Bazaar | one box | green roofs, two long vaults and a taller one across | fixed: vaults |
| Tarps by the park | one low outline | two rows, coloured by the wall, pale sheets by the trees | fixed: 40 tarps |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| West | the bazaar's end wall | 90 | refs/hala_mirowska/streetview/rmKms2JZJ-jTRmi_URYX0w_h024.jpg | yes | sand brick, green window frames, a round gable |
| North | the lanes between the halls | 0 | refs/hm_st_JP/street/map_484392919546980.jpg | no | shutters under the sheet roofs |
| East | the tarps | 270 | refs/hm_st_mid/street/map_3943572355728633.jpg | yes | crates of oranges and apples, striped awnings |
| South | the park path | 180 | refs/hm_st_stalls/street/map_1366449347046232.jpg | no | the path by the trees behind the pale sheets |

## 4. Roof

Cream sheet #d9d7ca with seams, roof lights #d3cc9c, green sheet #23a06b with small roof boxes, vaults #c3ccc8 with ribs.

## 5. Colour and material

Shutters #6d716f, brick #c2a277, tarps and fruit from two short lists. All M_STONE: no new material, no extra draw call.

## 6. Ground

The lanes stay open to walkers. Cards: "Bazar pod Halą", "Stragany przy parku".

## Night and hours

Night check: refs/hala_mirowska/night/hall_227024328867218.jpg 2026-12-24 (the stalls by the avenue are shut and dark)
Family: screens and shop glass
Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | none | none | none | the market is shut and unlit at night |

By day and in rain: the pale sheets are the brightest roofs of the frame; the wet lanes mirror the tarps.

## 7. Detail level and budget

L3, budgets: `mirow_market` 4050 triangles (3363 measured), `mirow_stalls` 2850 (2352 measured).

## 8. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| stall_halls | box under a flat roof that overhangs | 8.2 x 14 to 22 m, 4.1 m | u 107 to 140 | M_STONE | 1 stall halls |
| roof_lights | two sloped plastic faces | 3.7 m wide | over the aisles | M_STONE | 1 roof lights |
| bazaar | brick box, green roofs | about 14 x 90 m | south of Hala Mirowska | M_STONE | 2 bazaar |
| vaults | five-sided barrel shells | about 5 m wide | along and across the bazaar | M_STONE | 2 vaults |
| tarps | sagging sheet, 4 posts, counter, crates | 3 to 6 m | lanes and the park side | M_STONE | 3 tarps |
