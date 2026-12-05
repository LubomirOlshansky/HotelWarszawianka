# Urząd Ochrony Konkurencji i Konsumentów

## 1. Identity

A 138 m stone office slab closes the west edge of Plac Powstańców Warszawy.
Five rows of windows and dark reddish vertical accents sit between the tall base
and a pale upper strip. The low rear wing and the line of grey plant sit on the
yard side. The owner records seven above-ground levels and a height of 24.6 m.
[UOKiK building specification](https://uokik.gov.pl/download/21886#page=23)

## 2. Massing

Use the named outline centred on the long slab. From (−756.1, −121.9), the long
axis runs south-southeast (0.341, 0.940). The main block is about 138 × 16 m,
with small corner chamfers and a pale setback above the continuous cornice.
The low west wing attaches only to the south stretch. Streets and a rear drive
separate the office from the blue tower and the surrounding tall blocks.

3D check: refs/uokik/3dtiles/uokik_top.png 2026-12-01

Map survey: `python3 -I tools/massing_parts.py -830,-124,-698,20 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Blue office tower west of the site | h 70.0 m (LoD2), 20 corners, 36 x 27 m, 716 m2. LoD2 bands 30 m, 73 m, 77 m | Tall blue glass shaft on a red-brown podium, split from the slab by a drive. | not ours: existing powstancow_blue model |
| Bank range at −821, −79 | h 30.7 m (LoD2), 16 corners, 26 x 28 m, 610 m2. LoD2 bands 28 m, 31 m, 36 m | High street range behind the tower, west of the block. | not ours: separate bank property |
| Long upper slab | h 24.1 m (OSM tag only), 20 corners, 136 x 14 m, 1891 m2. LoD2 bands 24 m, 28 m | Continuous seven-level silhouette with a pale, shallow-setback top band and flat grey roof. | fixed: 21.4 m body and 24.6 m top band |
| Part at −788, −76 | h 24.1 m (LoD2), 51 corners, 35 x 20 m, 429 m2. LoD2 bands 32 m, 34 m | Grey western courtyard range below the blue tower. | not ours: existing Sienkiewicza north block |
| Harczyk tenement | h 20.8 m (LoD2), 40 corners, 35 x 30 m, 856 m2. LoD2 bands 27 m, 29 m, 31 m | Articulated corner tenement across the rear drive. | not ours: existing harczyk model |
| Administrative court | h 20.8 m (LoD2), 32 corners, 29 x 34 m, 687 m2. LoD2 bands 31 m, 35 m | Separate tall south-west block with a deep frontage and its own roof geometry. | not ours: existing nsa model |
| Bank range at −794, −9 | h 20.8 m (LoD2), 13 corners, 36 x 30 m, 785 m2. LoD2 bands 23 m, 28 m | Rear ranges behind Sienkiewicza with slate-green and grey roofs. | not ours: separate west block |
| Part at −746, 9 | h 20.8 m (LoD2), 11 corners, 28 x 15 m, 407 m2. LoD2 bands 29 m, 31 m | Tall west-side range behind the low rear wing, its roof steps up sharply. | not ours: separate rear property |
| Part at −761, −26 | h 20.8 m (LoD2), 29 corners, 17 x 28 m, 427 m2. LoD2 bands 27 m | Tall pale frontage extending west along Sienkiewicza. | not ours: existing sienkiewicza3 model |
| Part at −780, −63 | h 20.8 m (OSM tag only), 26 corners, 17 x 28 m, 444 m2. LoD2 bands 29 m, 31 m | Tall range above the Sienkiewicza corner to the west. | not ours: existing sienkiewicza4 model |
| Part at −771, 8 | h 10.9 m (LoD2), 21 corners, 18 x 13 m, 108 m2. LoD2 bands 14 m | Small courtyard infill among the west ranges. | not ours: separate rear property |
| Part at −754, −1 | h 7.6 m (LoD2), 12 corners, 29 x 15 m, 322 m2. LoD2 bands 8 m | Low adjoining back ranges around the interior yard. | not ours: beyond the rear annex seam |
| part at -716, 10 | h 4.3 m (OSM tag only), 4 corners, 14 x 0 m, 1 m2. LoD2 bands 25 m | Small pier or roof strip belonging to the same street slab. | fixed: carry the seam or bay in the facade plan |
| South ground-level part | h 4.3 m (OSM tag only), 31 corners, 64 x 17 m, 1021 m2. LoD2 bands 24 m, 28 m | South stretch continues the same slab and attic, with no break in the main cornice. | fixed: share the one continuous upper mass |
| part at -732, -54 | h 4.3 m (OSM tag only), 4 corners, 1 x 1 m, 0 m2 | Small pier or roof strip belonging to the same street slab. | fixed: carry the seam or bay in the facade plan |
| part at -732, -57 | h 4.3 m (OSM tag only), 7 corners, 18 x 1 m, 21 m2. LoD2 bands 25 m | Small pier or roof strip belonging to the same street slab. | fixed: carry the seam or bay in the facade plan |
| part at -734, -60 | h 4.3 m (OSM tag only), 4 corners, 1 x 1 m, 0 m2 | Small pier or roof strip belonging to the same street slab. | fixed: carry the seam or bay in the facade plan |
| part at -736, -52 | h 4.3 m (OSM tag only), 4 corners, 1 x 1 m, 0 m2 | Small pier or roof strip belonging to the same street slab. | fixed: carry the seam or bay in the facade plan |
| part at -739, -51 | h 4.3 m (OSM tag only), 4 corners, 1 x 1 m, 0 m2 | Small pier or roof strip belonging to the same street slab. | fixed: carry the seam or bay in the facade plan |
| part at -739, -58 | h 4.3 m (OSM tag only), 4 corners, 1 x 1 m, 0 m2 | Small pier or roof strip belonging to the same street slab. | fixed: carry the seam or bay in the facade plan |
| Southwest service wing | h 4.3 m (LoD2), 8 corners, 50 x 11 m, 475 m2. LoD2 bands 9 m, 10 m | A one-to-two-level flat projection against the rear slab, with dark plant on its low roof. | fixed: 8.9 m grey deck, keep the jog near its middle |
| part at -741, -57 | h 4.3 m (OSM tag only), 4 corners, 1 x 1 m, 0 m2 | Small pier or roof strip belonging to the same street slab. | fixed: carry the seam or bay in the facade plan |
| part at -743, -49 | h 4.3 m (OSM tag only), 4 corners, 1 x 1 m, 0 m2 | Small pier or roof strip belonging to the same street slab. | fixed: carry the seam or bay in the facade plan |
| part at -746, -52 | h 4.3 m (OSM tag only), 15 corners, 20 x 1 m, 21 m2 | Small pier or roof strip belonging to the same street slab. | fixed: carry the seam or bay in the facade plan |
| part at -746, -56 | h 4.3 m (OSM tag only), 4 corners, 1 x 1 m, 0 m2 | Small pier or roof strip belonging to the same street slab. | fixed: carry the seam or bay in the facade plan |
| Part at −753, −30 | h 4.3 m (LoD2), 9 corners, 17 x 7 m, 117 m2. LoD2 bands 27 m | End of the taller west-side Sienkiewicza range. | not ours: existing sienkiewicza3 model |
| North ground-level part | h 4.3 m (OSM tag only), 69 corners, 64 x 17 m, 1043 m2. LoD2 bands 24 m, 28 m | North stretch runs under the same continuous body and flat roof. | fixed: share the one continuous upper mass |
| part at -762, -120 | h 4.3 m (OSM tag only), 5 corners, 14 x 1 m, 5 m2 | Small pier or roof strip belonging to the same street slab. | fixed: carry the seam or bay in the facade plan |
| Garage at −762, −63 | h 4.3 m (OSM tag only), 6 corners, 7 x 4 m, 29 m2 | Small detached low roof along the rear drive. | not ours: detached garage behind the office |
| Part at −764, −11 | h 4.3 m (LoD2), 6 corners, 12 x 7 m, 75 m2. LoD2 bands 3 m | Low rear courtyard connector farther west. | not ours: beyond the service wing |
| Part at −765, −23 | h 4.3 m (LoD2), 18 corners, 17 x 18 m, 273 m2. LoD2 bands 27 m | West block ground-level outline beneath the taller Sienkiewicza end. | not ours: existing sienkiewicza3 model |
| Part at −774, −5 | h 4.3 m (LoD2), 7 corners, 21 x 13 m, 277 m2. LoD2 bands 9 m, 10 m | Small low deck within the neighbouring rear yard. | not ours: beyond the service wing |
| Part at −785, −72 | h 4.3 m (LoD2), 71 corners, 35 x 37 m, 834 m2. LoD2 bands 29 m, 32 m, 34 m | Property wrapping the courtyard west of the slab. | not ours: existing sienkiewicza4 model |
| Rear service entrance | h 4.0 m (LoD2), 7 corners, 6 x 4 m, 14 m2 | A small low cover beside the mid-block back wall and rear drive. | match: 4.0 m service volume |
| North and south roof plant | High spots along LoD2 run 3446 without separate footprints. | A larger cluster toward the north, a slender central ridge of service boxes and a much smaller south group inside the pale rim. | fixed: merge into a few plain roof volumes up to 26.7 m |
| East and end neighbours | Separate buildings outside the survey box. | The square separates the long office wall from the east frontage. Distinct blocks close both short ends beyond the streets. | not ours: existing NBP, TVP and separate square-edge buildings |

## 3. Facade

Five middle office rows run continuously along the square. Read the facade from
south to north as seven narrow groups of 6, 7, 7, 7, 7, 7 and 6 modules, each
separated by a wider accent axis. Feed `kit_rhythm` the sequence
`[1,1,1,1,1,1,1.45, 1,1,1,1,1,1,1,1.45, 1,1,1,1,1,1,1,1.45, 1,1,1,1,1,1,1,1.45, 1,1,1,1,1,1,1,1.45, 1,1,1,1,1,1,1,1.45, 1,1,1,1,1,1]`.
Use `kit_ribbon` in each group and `kit_lesenes` on the red-brown accents and narrow stone separators,
giving narrow paired panes the look of a `Bars.MULLION` window. The top has
a continuous finer row of about 76 dark openings in pale concrete. The base has
14 broad glazed bays, including the main entrance near the centre. The secondary glazing is quiet
at night, with recessed rectangular panes between stone piers. Modest stone returns
at the ends read as `[1, 1, 1, 1, 1, -0.55]` north and
`[-0.55, 1, 1, 1, 1, 1]` south. At the back use the simpler regular office
rows seen across the Sienkiewicza gap.

## 4. Roof

The top in `refs/uokik/3dtiles/uokik_top.png` is a flat grey ribbon with a
pale rim and a narrow raised strip toward the back. Set the largest grouped
plant in the north quarter and smaller boxes towards the south and middle.
Two round roof units sit on the low southwest wing near Sienkiewicza.

## 5. Colour and material

Use warm grey-buff wall `#b7aa97`, muted red-brown piers `#855e52`, dark
grey sash `#4b5357` and pale stone on the top band `#d5d0c0`.
Glass is cool blue-grey and the roof is `#5b626c`. Use M_STONE, M_PANE and M_PAVILION.

## 6. Ground

The main door reads as a dark recessed band amid wider ground-floor panes.
Keep the plaza sidewalk and the rear drive clear. Use the main wall and service
wing collision lines. A small civic plaque can mark the entrance.

## 7. Night and hours

Night check: no night photo (square and office-name searches returned daytime photos and night events elsewhere on the square), family default

Family: screens and shop glass

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | central plaza entrance and its high glass | warm cream | dusk to dawn | kit_lobby |
| flood | lower stone between the main entrance bays | low warm white | dusk to dawn | kit_flood(FLOOD_CREAM) |

By day and in rain: Morning light catches the long face and the pale upper strip. The wet plaza reflects a short warm run centred on the entrance.

## 8. Detail level and budget

L2 triangle budget 2475 for the 2450 triangle plan, including shell,
roof groups, low annex and light allowance.

```sh
python3 -I tools/facade_budget.py ribbon:25:7 ribbon:10:6 ribbon:1:76 lesenes:1:292 casement:40 panes:190 shopfront:13 shade:20 --base=310 --budget=2475
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| shaft | chamfered prism and inset top | 138 × 16 m, roof 24.6 m | along square | M_STONE grey-buff | one cornice and pale attic band |
| west wing | stepped flat projection | 50 × 11 m, deck 8.9 m | south end, toward back drive | M_STONE dark grey | low rear volume with two round units |
| plant | low connected roof groups | up to 26.7 m | inside flat roof rim | M_STONE grey | prominent north plant group |
| grid | grouped ribbons and lesenes | five main rows and fine attic row | square and end returns | M_PANE and M_STONE | dark red-brown vertical accents |
| lobby | broad base glass behind opening | central plaza bays | square access | M_PAVILION and M_STONE | warm threshold |
