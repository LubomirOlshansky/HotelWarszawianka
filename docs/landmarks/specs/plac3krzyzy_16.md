# Plac Trzech Krzyży 16 and 16A

## 1. Identity

plac Trzech Krzyży 16 and 16A on the corner of Nowy Świat, centre about (-153, 459), map buildings 6926 and 6925.

1. A low white classical corner under a seamed blue-grey roof.
2. A gabled window over each balcony.
3. A row of cafés with red awnings.

## 2. Massing

3D check: refs/tk_pl16/3dtiles/tk_pl16_top.png 2026-12-22, with its orbit views; levels from the 2018 laser roofs.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Corner house | one bent block, 24.1 m | L of 29 and 21 m, eaves 13.8 m, ridge 17.4 m | fixed: height and roof |
| 16A | one block | 9 x 16 m, 15.2 m | fixed: height |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| South | the square | 0 | refs/tk_street/crops/lk_p16_0.jpg; refs/tk_street/crops/lk_p16s_1.jpg | yes | twelve axes, two gabled windows over balconies, shops, red awnings |
| East | Nowy Świat | 90 | refs/tk_street/crops/lk_p16s_0.jpg | yes | nine axes, the middle one gabled |
| North | the yard | 180 | none (closed yard; read from the 3D view, h180) | no | plain windows |

## 4. Roof

Seamed sheet over the bent plan, hipped at the corner, roof windows and flues.

## 5. Colour and material

White #efece4, dressings #faf8f2, roof #667984, awnings #a8283a.

## 6. Ground

Lowest ground about 7.5 m. Both volumes collide. The café tables belong to krzyzy_square.gd.

## 7. Night and hours

Night check: refs/tk_street/crops/lk_p16s_0.jpg 2026-12-22

Family: floodlit stone

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | both street fronts | warm cream | dusk to dawn | kit_flood(FLOOD_CREAM) |

By day and in rain: the whitest wall of the square at noon; the red awnings are the accent.

## 8. Detail level and budget

L2. Triangle budget 3000; measured 2478.

## 9. Parts

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| corner house | prism | 29 and 21 m, 13.8 m | map outline | white plaster | 1 |
| 16A | prism | 9 x 16 x 15.2 m | west end | plaster, glass | 3 |
| gabled windows | kit and _ktri | 3 m wide | over balconies | white stone | 2 |
| roof | _tk_slope | 3.6 m rise | whole plan | sheet | 1 |
| awnings | _tk_awning | 2 m wide | shops | red canvas | 3 |
