# Pałac Mniszchów · Senatorska 34 · (−1380, −1074) · north-west of Senatorska, facing south-east · refs/bk_mniszech/photos/376_dir151_312626437001751.jpg

## 1. Identity

The Belgian embassy stands at the head of the long formal court. The plaque and door are
visible in the approach photos, though the number is too small to read. Map building 376
and the court axis locate the site. Keep the existing `mniszchow` card and tap order.

1. Four white fluted Corinthian columns carry a deep portico with a low, dentilled triangle.
2. A stepped white attic and a divided fanlight rise behind its grey gable.
3. Two ivory storeys have tall white sash grids, black rails, an orange oak door and flags.
4. Red clay hips with dark, white-windowed dormers and pale stacks surround a grey deck.
5. The garden has a second, smaller pediment over three French windows.

## 2. Massing

3D check: refs/bk_mniszech/3dtiles/bk_mniszech_top.png 2026-12-26

Checked the map overlay and all eight headings against
`python3 -I tools/massing_parts.py -1405,-1095,-1358,-1057 --heights`.
Local u runs north-east from the middle of the front at (−1377.3, −1066.1).
Positive v points into the court. Heights in metres above grade follow the two window
tiers and the column proportions. The LoD2 roof samples span several bands around 15–20 m.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Palace 376 | One 18-corner 40 × 21 m part, h 7.6 m, 818 m², LoD2 run 3250 centred at (−1382.09, −1074.58) | Two tall storeys over a low plinth, about 40 × 20 m to 11.2 m eaves | fixed: one continuous stepped body replacing the skin |
| Court centre | Two shallow steps of about half a metre each | Five bays advance in two stages, middle three under a raised white attic | match, 16 m and 11.2 m fronts with grey coping over the centre |
| Porch | Outside the red outline | Open sides, one row of columns, a grey pitched canopy about 11 × 5.5 m | fixed: extend to v 6.6, capitals at 9.85 m, apex at 13.7 m |
| Garden centre | Straight back | Two five-bay ranges either side of a shallow three-bay projection under a little gable | fixed: bring the middle 10 m out 0.65 m |
| Roof | Single outline | Long flat grey centre with four steep orange pitches and a dark strip at the foot | fixed: truncate the hips at a 27.6 × 7.5 m deck at 17.79 m |
| Court neighbours | Separate outlines at both front corners | Long perpendicular buildings with flat and green roofs down the drive | not ours: retain both city buildings |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| South-east | Senatorska court | 45 | refs/bk_mniszech/photos/376_dir151_186311480025875.jpg, refs/bk_mniszech/photos/376_dir151_312626437001751.jpg, refs/bk_mniszech/photos/376_dir151_382625686349801.jpg, refs/bk_mniszech/photos/376_dir151_489512799139932.jpg | yes | Four fluted columns, four wall pilasters, three short iron rails over the door and paired ground windows, one flanking bay then three more each side |
| North-west | Enclosed garden | 225 | none (trees and screen fence hide it in all four dir332 photos) | no | h135 and h180 show 5 + 3 + 5 axes, taller centre lights, dark rails and a small gable |
| North-east | Narrow side yard | 135 | none (dir061 looks through a gap at the neighbouring house) | no | h225 shows two rows with three close bays and a fourth beyond a wider pier |
| South-west | Trees and adjacent block | 315 | none (no clear view below the eaves) | no | h045 and h090 show the hip and the tree canopy, keep the obscured wall plain under the continuous bands |

Court `kit_rhythm` from left to right is `[1,1,1] [1] [1,1,1] [1] [1,1,1]`.
The ground floor has fine rustication, barred glazing and a double panelled door in the middle.
The belt separates it from tall divided upper windows with framed aprons and dark sills.
Three French windows sit between the wall pilasters. The front photos resolve the pediment
relief as stepped rakes and rows of white teeth around a plain inset field. The small panes
above belong to the lunette behind it. Garden rhythm is `[1,1,1,1,1] [1,1,1] [1,1,1,1,1]`.
The north-east end reads `[1,1,1,-0.45,1]` from the court. Its lower bays are less certain.

## 4. Roof

Read from `refs/bk_mniszech/3dtiles/bk_mniszech_top.png`, h000, h135, h225 and h315.
Four white sash dormers in two pairs face the court, six in two threes face the garden
and three sit on each end. Dark cheeks and shallow curved caps show against orange-red
tiles. Four rear stacks and a front pair stand near the deck rim. Small pale vents cluster
towards the ends of the grey deck. Their number and the fittings on the end hips are estimates.
Grey sheet metal covers the two pediments and the stepped attic.

## 5. Colour and material

From the sunlit dir151 views, keep the plaster warm off-white `#ded9c9`, with bright
white frames and columns `#fffdf7` and a clay accent `#b7604b`. Cool grey sills and
`PAL_IRON` rails separate the white joinery from the wall. The door is burnt orange
against `PAL_OAK`. Roof metal uses `PAL_ROOF_GREY` and `PAL_ROOF_DARK`.
Use the shared stone, pane and lamp codes throughout.

## 6. Ground

Set zero at the court door, with a landing at 0.18 m and a threshold at 0.42 m. The terrain
grid falls nearly 2 m at the north-east corner of the garden. Extend the plinth 0.6 m below
the lowest corner and give the body and each of the four column bases collision. Keep the drive
open between the columns and around the pair of flagpoles. Leave the mapped garden and
the parking court to the city.

## 7. Night and hours

Night check: refs/bk_mniszech/night/SOURCES.md 2026-12-26 · [King’s Day 2021 photo on page 12](https://belgium.pl/site/assets/files/2323/sponsorship_package_bd2022_30th_anniversary-1.pdf#page=12).
Only the indexed image description was available. It records a lit front, windows and special
event colours on the columns. Ordinary evening colours and hours below are design choices.
Family: floodlit stone
Profile: public_dark (ground-floor offices fade after work, upper rooms stay quiet)

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | Palace walls, columns and pediments | cream | all night | `kit_flood(FLOOD_CREAM)` |
| lobby | Suspended porch lantern over the door axis | warm amber | all night | `M_LAMP` |

The roof tiles stay dark at night: only the walls take the wash.

By day and in rain: morning sun catches the white flutes and blue-grey panes facing the drive. Wet paving picks up the warm entrance light below the cornice wash.

## 8. Detail level and budget

L3. Triangle budget 5600, aiming for 5000. The facade estimate was 4904 including 4040
for the massing, roof, dormers, portico and details. The finished mesh measures 5113.
Inspect the top, 45° court and 225°
garden turntable views and all four closeup lighting rows.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| body | Stepped prism with `kit_ledge_ring` and moulded cornice | 40 × 20 × 11.2 m | Across the court head | M_STONE ivory and white | 3 |
| ranges | `kit_joints`, `kit_casement`, white mullions and transoms | Two floors, openings about 1.5 × 3 m | Court, garden and NE end | M_PANE PAL_GLASS_DARK, white frames | 3 |
| centre | `kit_fluted_lesenes`, `kit_french_balcony`, `kit_door` | Three axes and four pilasters | Front and rear projections, door at front | M_STONE PAL_IRON and oak, M_PANE | 3, 5 |
| portico | `kit_column` FLUTED_CORINTHIAN, slab and `kit_pediment` | Four shafts about 1 m across, 11 m gable | In the court | M_STONE white and grey | 1 |
| attic | Two stepped prisms and `kit_round_window` | 11.6 m upper stage, 3.4 m lunette | Behind porch | M_STONE white, M_PANE | 2 |
| hips | Two truncated pitches with a flat lid | 6.5 m rise | Whole body | M_STONE clay and grey | 4 |
| dormers | `kit_dormer` with segmental cap and `kit_chimney` | 16 dormers and six tall stacks | Above eaves and near deck edge | Grey sheet, white stone, M_PANE | 4 |
| garden | `kit_pediment` with inset field | 10 m span | NW projection | White stone and grey sheet | 5 |
| entrance | Two poles and a hanging lantern | About 7 m poles | Either side of porch, lamp on axis | M_STONE, M_LAMP | 3 |
