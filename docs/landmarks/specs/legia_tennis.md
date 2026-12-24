# The tennis club's centre court, Łazienkowska: spec

Identity pin: two curved stands and a club house round the court at x 917, z 1548, west of Stadion Leguminy. Site key
`legia_tennis` (`_build_legia_tennis` in `game/scripts/landmarks/lazienkowska.gd`), found by the first points of its
four unnamed outlines and kept for the streamed path by `tools/bake_sectors.py` SITE_AREAS. Built 2026-12-24 for the
Legia and Torwar reel: the map drew the stands as brown-roofed houses with windows. The courts, the winter domes and
the training pitches are the place script `game/scripts/legia_courts.gd`.

## 1. Identity

1. Two open concrete stands, shallow arcs that face each other over the court.
2. Rows of green seats with red blocks, four dark stairheads in each stand.
3. Outside, a wall that leans out on ribs under the rim.
4. A small hall with an arched pale roof and a green front at the north end.
5. A low club house on the canal side.

## 2. Massing

3D check: refs/legia_tennis/3dtiles/legia_tennis_top.png 2026-12-24

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| west stand at 882, 1575 | a house on the stand's outline | an open raked stand, rim about 10.7 m | fixed: 13 rows, 1.8 to 9.6 m, rim 10.7 m |
| east stand at 942, 1523 | a house on the stand's outline | the same stand mirrored | fixed: the same |
| club house at 929, 1582 | 23 x 8 m | flat dark roof, one storey | fixed: 4.3 m |
| wing at 905, 1590 | small part | lower, flat | fixed: 3.4 m |
| hall at 916, 1523 | none | arched roof, about 5.6 m | fixed: 28 x 7 m, 5.6 m |
| air domes | none | three white domes, winter only | fixed: legia_courts.gd, shown in winter |
| hut at 944, 1519 | small part | a small shed | not ours: the city's own building pass draws it |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| west | Myśliwiecka | 270 | refs/legia_tennis/streetview/eGumLs1_LvDDT5kmx2gq7g_h090.jpg | yes | the leaning concrete back of the west stand on its ribs |
| south | the canal | 0 | none (trees hide it from the street, only the 3D view h000) | no | the club house, the stands' ends |
| east | the clay courts | 90 | none (inside the club, only the 3D view h090) | no | the east stand's back |
| north | the training pitches | 180 | none (inside the club, only the 3D view h180) | no | the arched hall |

## 4. Roof

The stands have none. The hall: a six-sided arch in two creams. The club house: flat, #565a5c.

## 5. Colour and material

Concrete #cfcdc3, treads #a9ab9d, seats #5c8a63 and #b04a3e, fence green #1f6e53, hall roof #e6dfcd. All M_STONE.

## 6. Ground

The courts lie level on the highest ground under them; the pitches follow the ground (`legia_courts.gd`).

## 7. Night and hours

Night check: no night photo (a closed club, no street photo shows it at night), family default

Family: residential grid

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | the stands are dark at night | none | none | none, an open stand has no windows and the club house keeps its few lit panes |

By day and in rain: the seats of the east stand take the afternoon sun; no night light.

## 8. Detail level and budget

L2, triangle budget 2300 (`check_mesh_quality.gd`), 2152 used.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| stands | stepped arcs | 57 m long, 16 m deep, 10.7 m | both sides of the court | M_STONE | 1 |
| seats | strips | 13 rows, 8 blocks each | on the treads | M_STONE | 2 |
| stairheads | prisms | 2.6 x 3.6 m, 8 | in the stands | M_STONE | 2 |
| backs | leaning wall, beams | 9 ribs each | under the rim | M_STONE | 3 |
| hall | box, arch | 28 x 7 m | the north end | M_STONE | 4 |
| club_house | two prisms, panes | 23 x 8 m | the south end | M_STONE, lit panes | 5 |
