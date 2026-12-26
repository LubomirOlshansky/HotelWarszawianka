# Karowa convent yard: spec

Identity pin: the work yard of the Visitation convent behind Karowa, footprint centres x -451 to -402, z -923 to -869, inside the convent's walled plot below the Wizytki side of Karowa's bend. Site key `karowa_yard` (`_build_karowa_yard` in `game/scripts/landmarks/karowa_yard.gd`), quiet (no card), found by `YARD_AT` on the unnamed OSM outlines and kept for the streamed path by `tools/bake_sectors.py` SITE_AREAS. Built for the Karowa reel pilot, job 3b (F 2026-12-22: "this should look right", pinning the yellow garage-door block).

The map drew seven generic outbuildings from the zone house types: yellow and orange blocks with garage doors, grey lids. The 3D view shows low white houses with red tile roofs round a small sandy yard.

## 1. Identity

1. Low white-plastered houses and ranges, small plain windows.
2. Red tile roofs, steep on the long range, hipped on the square house.
3. A long low range along the plot wall with a grey lean-to roof.
4. The big old house with a dark grey-brown pyramid roof, one chimney, a dark timber upper floor and a lower hipped wing.
5. An open timber shed and wood piles in the yard.

## 2. Massing

3D check: refs/karowa_yards_t/3dtiles/karowa_yards_t_top.png 2026-12-22

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| long range at -428, -899 | outbuilding 30.4 x 9.6 | steep red gable, two storeys | fixed: eave 5.2, rise 4.3 |
| annex at -425, -893 | 9.8 x 4.3 | low red lean | fixed: eave 3.3, rise 1.9 |
| square house at -433, -884 | 12.3 x 11.0 | hipped red roof, arched gate | fixed: eave 5.4, rise 4.6, arched gate |
| south range at -427, -869 | 23.8 x 17.9 | long hipped red range | fixed: eave 5.6, rise 3.8 |
| lean-to range at -451, -899 | 29.3 x 5.9 | low range, grey mono roof, white wall | fixed: eave 3.4, rise 1.3 |
| pyramid house at -403, -889 | 14.1 x 15.4 | dark pyramid roof, lower wing | fixed: main 9 x 9, eave 5.7, rise 5.2; wing 14 x 6.4, eave 3.4 |
| open shed at -406, -904 | 6.0 x 2.2 | four posts, lean roof | fixed: four posts and a lean roof |
| gatehouse at -427, -923 | 12.9 x 7.8 | small red-roofed house | not ours: the map's outbuilding stays |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| long faces of each range | the yard | 90 | refs/karowa_yards/street/map_1526846522267327.jpg | yes | white plaster, small windows in a row, plinth |
| north-west end of the pyramid house | the garden | 270 | none (closed convent yard, only the 3D view h270) | no | cream ground floor, timber upper floor, windows |
| short faces | the plot wall | 180 | none (closed convent yard, only the 3D view h180) | no | blank plaster, the arched gate on the square house |

## 4. Roof

From the top view: gables along the long axes, hips on the square and south houses, a pyramid on the old house with a lower hipped wing, one chimney on the pyramid roof.

## 5. Colour and material

| Part | Colour | Material code |
| --- | --- | --- |
| Plaster | #efeadc | M_STONE |
| Tile roofs | #9e4a3c | M_STONE |
| Lean-to roof | #7f8386 | M_STONE |
| Pyramid roof | #4f4a46 | M_STONE |
| Timber | #8a6a45 | M_STONE |

No new material or draw call.

## 6. Ground

The yard's sand, the garden and the walls are the map's and `karowa_garden.gd`'s.

## 7. Night and hours

Night check: no night photo (closed convent yard, no night photo shows it), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | the yard has no lit windows or signs | none | none | none, closed yard with no night light |

By day and in rain: white walls and red roofs take the late morning sun from the south-east; no night light.

## 8. Detail level and budget

L2, triangle budget 4200 (`check_mesh_quality.gd`), 3352 used. Budget exception: eight buildings in one site (about 500 each).

Shots: F's frame (`--cam=-401.43,2.14,-938.58 --yaw=79.82 --pitch=-25.50 --size=167.50`), then `tools/turntable.sh karowa_yard`.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| ranges | prism, gable or hip roof | 5 to 30 m long | the five outlines | M_STONE | 1, 2, 3 |
| pyramid_house | block, timber band, hip roof, wing, chimney | 9 x 9 m and 14 x 6.4 m | -403, -889 | M_STONE | 4 |
| shed | four posts, lean roof | 6 x 2 m | -406, -904 | M_STONE | 5 |
| wood_piles | three stacks | 2.6 x 1.2 m | the yard | M_STONE | 5 |
