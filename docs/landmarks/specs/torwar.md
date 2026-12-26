# Torwar (Łazienkowska 6a): spec

Identity pin: the arena on the outline named Torwar, centre x 1240, z 1275. Site key `torwar` (`_build_torwar` in
`game/scripts/landmarks/lazienkowska.gd`). First written 2026-11-15 as a dress over a street block; built whole on
2026-12-24 for the Legia and Torwar reel (F's frame), because the block drew red ribs and a teal strip on the roof,
yellow walls, open brick yards and a plain white lid over the entrance. The block `25844922` is dropped.
Photos (reference only, never shipped): F's T45 set, Mapillary and Street View round the hall, the 3D view.

## 1. Identity

1. On Łazienkowska a white portico over the whole glass front: twelve slender round columns, a deep plain
   entablature with TORWAR in grey letters, a low curved parapet over the middle.
2. A huge flat dark felt roof with one round vault along its middle, white crescents at the vault's ends.
3. Long sides: brick below, a pale storey of tall windows with lattice panels between white pilasters.
4. Low brick annexes with pale flat roofs at the corners, a long one with a dark roof on the west.
5. The entrance block's grey-green roof with a white barrel rooflight running into a felt vault.

## 2. Massing

Heights over the lowest ground under the hall; the forecourt lies about 2 m higher.

3D check: refs/torwar/3dtiles/torwar_top.png 2026-12-24

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| hall | outline 78.7 x 98.6 m, 14 m | flat roof about 13.5 m | fixed: 13.2 m walls and a 0.55 m eave |
| vault | none | a round vault 33 x 83 m over the middle | fixed: rise 5.6 m |
| entrance block | 40 x 32 m, 14 m | 15 m, lower wings at both sides | fixed: 15.2 m, wings 14.4 m |
| portico roof | 10.9 m canopy, v 7.6 to 10.3 | the entablature in front of the glass | fixed: 13.3 to 15.9 m |
| corner annexes | parts of the outline | brick, 5 to 6 m | fixed: 5.4 m north, 6 m south |
| west annexe | outside the outline | long, dark roof, 5 m | fixed: 5.2 m |
| cooling plant | 4.3 m part, north-west | white house under eight fan units | fixed: 6 m and the units |
| plant block, north | part of the outline | about 11 m | fixed: 11.4 m |
| curved terrace, south-west | none | a pale slab over a glazed corner | fixed: 5.2 m |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| south | Łazienkowska | 0 | refs/torwar/streetview/OTEwILfeOPrIRszVIX8Y_g_h320.jpg | yes | the portico, dark glass, the low wings, flags |
| west | Torwar II | 315 | refs/torwar/streetview/CAoSF0NJSE0wb2dLRUlDQWdJREV5Yk9IbUFF_h090.jpg | yes | brick annexes, the amber window, the pale storey with pilasters |
| east | the car park | 90 | refs/torwar/street/map_1142800039548183.jpg | no | ten windows between pilasters over brick |
| north | the viaduct | 180 | refs/torwar/street/map_1194246207759855.jpg | no | pilasters, lattice panels, the plant block |

- **Portico**: columns 0.72 m round, 3.4 m apart, to 13.3 m; entablature 13.3 to 15.9 m; TORWAR in pixel letters.
- **Glass front**: `kit_curtain` in three storeys, 2.4 to 13.9 m, ten bays, white fins; four bays on each flank.
- **Long sides**: ten bays of 9.2 m, windows 6.4 to 11.6 m, lattice 3.2 m wide in each, pilasters 1.4 m.

## 4. Roof

Felt #53575a with joints and ten white rooflights; the vault in 14 strips of two greys; annexes cream #d8cbb2 inside
their brick rims; the entrance roof #6d7b77 with the ribbed rooflight, its felt vault and nine small roof boxes.

## 5. Colour and material

White #eeede6, walls #e9e4d6, brick #a4503c, eave #6d3f36, glass #46565f, lattice #d8d6cc over #8f948f, letters
#6f757b. All M_STONE but the letters (M_LAMP) and the lit panes. No new material, no draw call.

## 6. Ground

The forecourt is red brick paving (`tools/legia_ground.py`). The car stops at the hall, the cooling plant and the
west annexe.

## 7. Night and hours

Night check: no night photo (none of the street photos of the hall is taken at night), family default

Family: neon and letters

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| letters | TORWAR on the entablature | white | all night | M_LAMP faces |
| lobby | the glass front and flanks | warm white | evenings | kit_night public_dark with kit_curtain |

By day and in rain: the white front and the pale storey take the sun from the south-west; the wet forecourt carries
the letters' light.

## 8. Detail level and budget

L2, triangle budget 2700 (`check_mesh_quality.gd`), 2507 used. No draw call added.

Not built: the red logo on the roof edge, the flags and the banners by the entrance, the hall's inside.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| hall | prisms, bands, cap | 78.7 x 98.6 m, 13.7 m | the outline | M_STONE | 2, 3 |
| vault | barrel, crescents | 33 x 83 m, rise 5.6 m | the hall's middle | M_STONE | 2 |
| windows | panes, lattice | 5.5 x 5.2 m, 26 | the hall's upper storey | lit panes, M_STONE | 3 |
| annexes | boxes with set-in roofs | 10 masses | the corners, west side | M_STONE | 4 |
| cooling_plant | house, 13 fan units | 7.3 x 19 m | north-west | M_STONE | 4 |
| house | box, curtain, wings | 40 x 32 m, 15.2 m | behind the portico | M_STONE, glass | 5 |
| rooflight | two barrels | 10 to 13 m wide | the house's roof | M_STONE | 5 |
| portico | columns, entablature, parapet | 40 m, to 17.8 m | v 7.6 to 10.3 | M_STONE | 1 |
| letters | pixel faces | 9 x 1.2 m | the entablature | M_LAMP | 1 |
