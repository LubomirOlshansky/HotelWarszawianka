# Nowy Świat 2

## 1. Identity

ul. Nowy Świat 2 on the corner of Książęca, centre about (-110, 440), map building 9156 (was the photo front pf_b9156).

1. The rounded corner of the street, in three facets.
2. An arched gable with an oval window before a tall mansard block.
3. Green letters on the roof (SIKOR, a parody).

## 2. Massing

3D check: refs/tk_north/3dtiles/tk_north_top.png 2026-12-22, with its orbit views; levels from the 2018 laser roofs.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Corner house | one block, 24.1 m | 17 x 22 m, eaves 22.7 m, roof 26.6 m | fixed: height and roof |
| Mansard block | none | 6.5 x 5.6 m, 28.9 m | fixed: added |
| Yard wing | the same outline | 17-20 x 6 m, 24.2 m | fixed: split |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| West | Nowy Świat | 315 | refs/tk_street/crops/lk_ns2_1.jpg; refs/tk_street/crops/lk_ns2_0.jpg | yes | two, three and two axes, tall arched windows over the shops, a long balcony, the arched gable |
| South | Książęca | 0 | refs/tk_street/crops/lk_ks6_2.jpg; refs/tk_street/crops/lk_ns2_0.jpg | yes | two axes and the rounded corner, balconies on the upper floors, roof letters |
| East | the yard | 90 | none (closed yard; read from the 3D view, h090) | no | plain plaster |

## 4. Roof

Silver seamed mansard, rust stains and studio windows on the flat, four stacks.

## 5. Colour and material

Plaster #d9c6a0, lower floors #b3a384, dressings #e6d8ba, roof #a3adb2.

## 6. Ground

Lowest ground about 7.5 m. Both volumes collide.

## 7. Night and hours

Night check: refs/tk_street/crops/lk_ns2_0.jpg 2026-12-23

Family: neon and letters

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| letters | roof edge on Książęca | green | dusk to dawn | kit_letters in M_LAMP |

By day and in rain: the west front glows in the evening sun; the silver roof is the lightest patch of the corner.

## 8. Detail level and budget

L3. Triangle budget 4000 (exception: a corner house on the hero side of the reel frame); measured 3261.

## 9. Parts

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| body | prism | 17 x 22 x 22.7 m | map outline | plaster | 1 |
| mansard | _tk_slope | 3.9 m high | street sides | silver sheet | 1 |
| gable | _tk_arch_gable | 7.2 m wide | Nowy Świat | plaster | 2 |
| mansard block | _tk_hood | 6.5 x 5.6 m | behind the gable | dark sheet | 2 |
| letters | kit_letters | 1.9 m high | roof edge | lamp | 3 |
