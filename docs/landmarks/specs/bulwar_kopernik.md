# The bank by the science centre and its moored ships (`bulwar_kopernik` and `statki_powisle`)

## 1. Identity

The last piece of the left bank between the splash plaza and the long steps. A bank of rounded
warm field stones holds the museum's terrace above the lane, with an iron railing on cast posts.
Upstream the viewing plaza goes down to the river in two levels of pale seat rows and four narrow
stairs. A long red paddle ship and a dark party barge under a white tent lie off the quay. From
above, the red awning with its two drums and the three white peaks tell the boats apart.

## 2. Massing

3D check: refs/blvd/plan_C.png 2026-12-26, no 3D view (orthographic plan with OSM's walls, flights and shore; panoramas of 25 June 2024 and 26 August 2026 on sheets 07 to 13 give the heights. The 3D view is older than the finished bank.)

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| upper bank | flights 675, 676 and 678 on a blurred slope | not checked, older than the bank | fixed with six rows between the flights |
| lower bank | flight 679 and paths 6098, 6103 | not checked, older than the bank | fixed with grey setts west of 679 and three rows east of it |
| museum wall | walls 1488 to 1490, lane 7343 | stone bank up to 3 m on sheets 08 and 09 | fixed with a sloped field-stone face |
| ramp walk | path 323 | rises between two stone banks on sheet 08 row 5 | fixed with a second bank of setts and its own railing |
| restaurant ship | boat outline 7116 | long red ship, two decks, on sheet 10 rows 2 and 3 | fixed at 38 x 7 m, size estimated from the panoramas |
| party barge | none | blue outline on sheet 10 rows 1 and 4 | fixed at 36 x 8 m, daytime look estimated |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| lane side | the river | 45 | refs/blvd/sheet_08.jpg | yes | field stones, grey setts below, two railings, shrubs and the white museum |
| plaza side | downstream | 315 | refs/blvd/sheet_10.jpg | no | the red ship behind the plaza's edge |
| promenade | inland | 225 | refs/blvd/sheet_12.jpg | no | rows and rails towards the science centre |
| quay face | the river | 45 | none (the supplied cameras are on land) | no | plain stone face inferred from the neighbouring quay |

## 4. Roof

The ship has a red awning with a shallow ridge over most of its upper deck, a white wheelhouse
with a red lid and a banded funnel. The barge's tent rises to three white peaks.

## 5. Colour and material

Field stones `#c7ad98` to `#ac897b` in dark mortar, setts `#928c85`, seat tops `#c6c3bb` with
a pale nose `#ded9cc`, iron `#282e34`. Ship red `#b5382c`, hull `#23262a`, white `#ece7dc`.

## 6. Ground

Plan C uses origin (265, -1041), u upstream (0.7133, 0.7009), v inland. Promenade -17.05, low walk
-20.3, quay -21.9, river -23.13, terrace -14.3. The levels are SUNKEN rings `bk_*` in
`map_builder.gd`, the water strip at the foot is `quay_water_bk_0` to `_3`. Six GRID_HOLD nodes
keep the promenade's inland edge flat. Crowd seats use `bk_low*` and `bk_rows*`.

Hulls, for the boat race: ship centre u 0, v -9, 38 x 7 m; barge centre u 57.5, v -12, 36 x 8 m;
both lie along u.

## 7. Night and hours

Night check: refs/blvd/sheet_10.jpg 2026-08-26 (dusk, rows 1 and 4)
Family: bridge and river
Profile: public_dark

| element | where | colour | hours | kit |
| --- | --- | --- | --- | --- |
| edges | unbroken line round the barge and under its eaves | blue | dusk to dawn | M_LAMP |
| edges | under the ship's awning | warm amber | dusk to dawn | M_LAMP |
| screen | saloon and tent windows | warm white | dusk to dawn | M_PAVILION |

By day and in rain: the pale seat noses and the red awning catch the low sun, wet setts darken under the shared weather.

## 8. Detail level and budget

L3. Triangle budget 7000 for `bulwar_kopernik` and 7000 for `statki_powisle`.
Each site emits into the existing city surface with no extra material or light nodes.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| rows | treads and riser faces | 6 and 3 rows | plan C u 107-158 | M_STONE | pale nose on every row |
| flights | treads with iron hand rails | 2.4 m clear | OSM 675, 676, 678, 679 | M_STONE | two short flights and one long diagonal |
| setts | staggered courses | 1.6 m high | plan C u 0-105 and the ramp | M_STONE | five courses |
| field bank | sloped stone face | up to 2.7 m high | plan B u 200-325 | M_STONE | four courses of rounded stones |
| rails | two pipes on posts | 1 m high | terrace edge and ramp | M_STONE | wide shoe on the cast posts |
| ship | raked hull, two decks | 38 x 7 m | plan C u 0, v -9 | M_STONE, M_PAVILION, M_LAMP | paddle drums, awning, funnel, red hoops |
| barge | blunt hull, glazed tent | 36 x 8 m | plan C u 57.5, v -12 | M_STONE, M_PAVILION, M_LAMP | three peaks, blue outline |
