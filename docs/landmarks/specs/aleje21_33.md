# Al. Jerozolimskie 21 to 33: spec

Site key `aleje21_33` in `game/scripts/landmarks/aleje_mid.gd` (`_find_aleje21_33`, `_build_aleje21_33`). Written 2026-12-25 for the way to the quest "Tajny klient". The south row of seven houses from the Rotunda's square to Krucza. It replaces the photo fronts `b4604`, `b171`, `b111`, `b172`, `b112`, `b174` and `b173`. Unnamed: no card.

## 1. Identity

1. Seven different fronts in one line: re-clad panels, balcony columns, brown-grey stone at the corner.
2. No. 27, the one old front: arches over two floors between half columns.
3. Set-back attic floors with rails under a thin eave.
4. Tall avenue shops, four floors over them with a balcony on every second axis, and a painted gable at the Rotunda's square. On Krucza, street-level shops have a low mezzanine above.

## 2. Massing

3D check: refs/rj_m/3dtiles/rj_m_top.png 2026-12-25

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| seven houses, -701 to -518 | eight outlines, h 23 to 26 m | one eave line at about 22 m, attics to 26.4 m | fixed: one height, attics 1.5 m behind |
| wing on Krucza at -525, 425 | own outline | one storey lower | fixed: 23 m |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| north | Al. Jerozolimskie | 180 | refs/rj_street/S_0618_0391_2026-05-21_72614.jpg, refs/rj_street/S_0641_0400_2026-05-21_17897.jpg, refs/rj_street/S_0685_0415_2026-05-21_75311.jpg | yes | bays, balconies, no. 27's arches, shops, the bare stone corner (its old poster in the 3D view is gone in 2026) |
| east | Krucza | 90 | refs/rj_street/S_0533_0361_2026-05-21_93744.jpg | yes | nine bays, an iron balcony column, the pharmacy corner and small shops |
| west | the Rotunda's square | 270 | none (blind gable, 3D view only) | no | the painted wall |
| south | the yard | 0 | none (closed yard, 3D view only) | no | plain window columns, a balcony stack here and there |

## 4. Roof

Dark tar, party walls between the houses, chimneys, hatches and vents.

## 5. Colour and material

| Part | Colour | Material code |
| --- | --- | --- |
| Panels | #cdc0a6 | M_STONE |
| Plaster | #d9ceb2 | M_STONE |
| No. 27 | #dccfb0 | M_STONE |
| White house | #e4e2da | M_STONE |
| Corner stone | #9d8f7b | M_STONE |

No new material or draw call.

## 6. Ground

The two Krucza shop rows reach 4.75 m above the base datum. The stone mezzanine
above has a row of 1.6 × 1.2 m panes centred at 5.85 m on the upper storey's axes,
below the existing ledge at 7 m. The shell is open behind the shop fronts, with
stone returns at the ends. Each threshold follows its own pavement samples.

From the avenue corner, the 31.4 m north face has ZIELARNIA in pharmacy green
with cream lettering, GUZIK in dark red, KLUCZE in yellow with black lettering,
a brown glazed house door, then OGÓREK with a 6 m dark green awning. The 21.7 m
south face has blue KSERO with cream lettering, an unnamed florist under a
green awning, white PRALNIA with blue lettering, and another glazed house door.
ZIELARNIA, KLUCZE, KSERO and the florist have recessed trade displays.

The car stops at the outlines; tables, hedges and parked cars are `aleje_mid_life.gd`.

## 7. Night and hours

Night check: no night photo (the street sets of May and September 2026 are by day), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | home windows, shop glass and small shop names only | none | all night | none, the real house has no facade light |

By day and in rain: the row is in its own shade most of the day, so the pale balconies carry the rhythm; the shop names show in the wet pavement.

## 8. Detail level and budget

L2, triangle budget 13400 (`check_mesh_quality.gd`). An exception to the level's range: one site carries a whole street block of 185 m, merged in the shared material, no draw call of its own.
The Krucza refit raised the measured count from 12622 to 13381 triangles.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| houses | prisms | seven, 26.4 m | the row | M_STONE | 1 |
| balconies | kit_balcony_run | 2.7 x 0.95 m | houses 25, 29, 31 | M_STONE | 1 |
| palace | columns, arches, cornice | 25 m wide | no. 27 | M_STONE | 2 |
| attics | set-back prisms, rails | 4.5 m | over the eave | M_STONE | 3 |
| avenue shops | kit_shop_band, fascias | 7 m base | Al. Jerozolimskie | M_PANE | 4 |
| Krucza shops | kit_ground_row, flat boards | 4.75 m base | east corner and wing | M_STONE, M_PANE | 4 |
| mezzanine | kit_panes | 1.6 × 1.2 m | above the Krucza shops | M_PANE | 4 |
