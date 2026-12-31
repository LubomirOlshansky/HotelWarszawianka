# Krucza 51: spec

Site key `krucza51` in `game/scripts/landmarks/aleje_mid.gd` (`_find_krucza51`, `_build_krucza51`). Written 2026-12-25 for the way to the quest "Tajny klient". The taller corner house at Krucza with the steak-and-fish pub. It replaces the photo front `28126642`. Unnamed: no card.

## 1. Identity

1. Two tiers of tall columns with open balconies on five bays of the avenue and round the corner.
2. One storey higher than its neighbour, with a small mast.
3. The pub's row of lit boards under granite piers.

## 2. Massing

3D check: refs/rj_m/3dtiles/rj_m_top.png 2026-12-25

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| corner block at -568, 293 | one outline, h 27 m | 27 m with a set-back top | fixed: two open tiers, attic 1.25 m behind |
| no. 42 at -640, 360 | own outline | lower by 2 m | not ours: the neighbour, dressed by the site aleje42 |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| south | Al. Jerozolimskie | 0 | refs/rj_street/N_0549_0350_2026-05-21_46888.jpg, refs/rj_street/N_0580_0365_2026-05-21_33326.jpg | yes | five bays of columns, two tiers, attic, the pub |
| east | Krucza | 90 | refs/rj_street/N_0548_0349_2026-05-21_89640.jpg | no | columns round the corner, then window columns |
| west | the yard | 270 | none (closed yard, 3D view only) | no | plain window columns, a balcony stack here and there |

## 4. Roof

Dark tar, party walls, chimneys, the mast over the corner.

## 5. Colour and material

| Part | Colour | Material code |
| --- | --- | --- |
| Stone | #ddd0b6 | M_STONE |
| Columns | #ece4d2 | M_STONE |
| Granite | #55555a | M_STONE |
| Pub boards | #23211f | M_STONE |

No new material or draw call.

## 6. Ground

Krucza has a polished grey granite base `#6e7278` up to the first-floor line,
with deep display windows and a single step at the shop doors. OBIADEK and
KAJZERKA occupy the corner arcade, with recessed glass doors at pavement
level. Farther north, plain dark or screened glazing leads to the TANIE TOMY
board. APTEKA has red letters and a green cross north of Widok, next to the
navy awning. The granite passage jambs follow the
original car opening. On the avenue, the pub's arcade floor and entrance
follow the local pavement.

The ground-floor refit uses open Mapillary photos from 2020–2022 and field
notes dated 31 Dec 2026.
The correction removes the shoe shelf and boots, hedge planters, poster inserts,
small signs and display goods in dark bays. On the yard side, it drops the base
panes and bars and two balcony stacks on the long west wall.

## 7. Night and hours

Night check: no night photo (the street sets of May and September 2026 are by day), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | home windows, shop glass and small shop names only | none | all night | none, the real house has no facade light |

By day and in rain: the columns stand white before dark recesses; the pub's boards glint on the wet crossing.

## 8. Detail level and budget

L2, triangle budget 6400 (`check_mesh_quality.gd`). An exception to the level's range: two open tiers with real columns on two streets.
The Krucza correction reduced the measured count from 7020 to 6072 triangles, under the 6300 target.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| body | prisms | 100 x 18 m, 27.4 m | corner | M_STONE | 2 |
| tiers | cut ring, columns | 1.2 m deep, 5.3 to 19.2 m | south and south-east | M_STONE | 1 |
| mast | beams and boxes | 7.5 m | roof | M_STONE | 2 |
| pub | boards, piers, signs | 4.6 m | ground floor | M_PANE | 3 |
