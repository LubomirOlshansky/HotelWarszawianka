# Luzik (`lussi`)

## Identity

A tiny late-night zapiekanka kiosk from 1991 on the Aleje Jerozolimskie edge of the station square. The two-line white LUZIK / ZAPIEKANKI sign, red side panels and warm serving hatch are its street face. The May 2026 street photos show the black-and-white sign in use.

## Massing

3D check: refs/lussi/3dtiles/lussi_top.png 2026-12-03

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Kiosk | 8 corners, 6 × 3 m, 16 m², 4.3 m tag, no LoD2 | Small reddish box on the pavement edge, around 6 × 3 m and 2.5–3 m high | fixed: rectangular 6.0 × 2.8 × 2.8 m body centred at (-1108.5, 525.1) on the mapped outline |
| Kiosk roof lip | No separate mapped volume | Thin flat cap over the serving face | fixed: shallow roof lip, with the updated sign below it |
| Dark object to the west | No mapped building | Small open dark object across the steps, absent as a clear fixed stall in May 2026 street views | differs: omit the unconfirmed stall |

The fitted box follows the Aleje at an east-north-east angle. In the top and oblique views it is the red object just south of the east bed, about one third of the way west from the east pavilion.

## Facade

The pavement face has a wide service hatch, a smaller display panel, and solid end cheeks. Its rhythm is `[2, 1, -1]` from west to east. Use a recessed warm ribbon for the hatch, a short sill, a dark menu board and a pair of red accents. The black fascia reads LUZIK above ZAPIEKANKI. The east return has a red panel and a second LUZIK fascia, as seen along the approach in `refs/srodm3/map_2959989730995896.jpg`.

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| front | the Aleje pavement, south-southeast | 0 | refs/srodm/street/map_2959989730995896.jpg, refs/srodm/street/map_1009859648395070.jpg | yes | A dark serving hatch between red panels, a drinks fridge, and a lit name board across the full width. |
| east end | the westbound approach, east-northeast | 90 | refs/srodm/street/map_481876486444910.jpg, refs/srodm/street/map_464941974571218.jpg | yes | A closed red panel under the same name board, read from the lane. |
| west end | the eastbound pavement, west-southwest | 270 | refs/srodm/street/map_1451293455262925.jpg, refs/srodm/street/map_517060629421758.jpg | no | A closed red cheek with a short return of the board. |
| back | the station square, north-northwest | 180 | none (every photo found is from the Aleje side) | no | A plain dark wall. |

## Roof

A single flat charcoal cap with a thin lip, as in `refs/lussi/3dtiles/lussi_top.png`. The existing street photos show a shallow sign fascia over the hatch and no projecting fabric awning.

## Colour and material

Charcoal wall (`PAL_DARK_DOOR`), red panels (`PAL_SIGNAL_RED`), pale metal frame (`PAL_ALUMINIUM`). The sign uses neutral white. The hatch is warmer than the fascia and roof.

## Ground

The rectangle sits on the lower streetward edge of the square near Al. Jerozolimskie 50. Car collision follows the kiosk body. The sign fascia and counter remain within the kiosk frontage.

## Night and hours

Night check: no night photo (recent photographs available in daylight), family default

Family: neon and letters, screens and shop glass

Profile: glass_lantern

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| letters | two lines on the pavement-side fascia | neutral white | all night | landmark neon LUZIK and ZAPIEKANKI |
| letters | east fascia | warm white | dusk to dawn | `kit_letters` with `M_LAMP` |
| lobby | serving hatch | warm amber-white | all night | `kit_ribbon` with `glass_lantern` |

By day and in rain: Low sun picks out the red cheeks and sill. Wet paving catches the light from the hatch and the white sign.

## Detail level and budget

L2, 130 triangles with the east fascia and lettering in the 135-triangle budget. The j4 sightline reaches the east fascia at about 33 m with both station footprints clear along the ray. Check the top view, the lane and the pavement-facing closeups by day and night.

## Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| shell | rectangular prism | 6.0 × 2.8 × 2.8 m | mapped kiosk | M_STONE, PAL_DARK_DOOR | compact stall |
| lip | shallow flat cap | approximately 6.2 × 3.0 m | above the fascia | PAL_ROOF_DARK | flat roof |
| hatch | kit_ribbon and kit_ledge | about 2.5 × 1.0 m | pavement face | PAL_ALUMINIUM, M_PANE | serving window and counter |
| fascia | kit_ledge and landmark neon | two lines in a dark band | over hatch and display | PAL_IRON, white lettering | kiosk name |
| menu | kit_ledge | about 0.8 × 0.7 m | beside hatch | PAL_IRON, PAL_ALUMINIUM | menu display |
| cheeks | kit_lesenes | slim red panels | service face ends | PAL_SIGNAL_RED | red accents |
