# Dom Oficerski Funduszu Kwaterunku Wojskowego

## 1. Identity

Myśliwiecka 11 is the pale residential house by Park Tadeusza
Mazowieckiego. Its four tiled end pavilions, long ridge, recessed west
court and round stair projection distinguish this address.
The heritage inventory credits Kazimierz Mieszkis.
[National heritage inventory](https://zabytek.pl/pl/obiekty/dom-pracownikow-szpitala-699177)

## 2. Massing

Use the named 29-corner outline. The northwestern corner is
(466.6, 1107.5) and the short north edge runs along (0.989, −0.149).
The narrow central body stands back from the east pavilions by about
2 m, with a deeper west court. One contiguous LoD2 run contains this
building and Breslauer only. Their shared run centre is (431.71, 1089.91).
The old street block is `194448938`.

3D check: refs/dom_oficerski/3dtiles/dom_oficerski_top.png 2026-12-01

Map survey: `python3 -I tools/massing_parts.py 452,1093,510,1161 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Main north–south spine | Named 45 × 25 m, 747 m² footprint, h 19.0 m. LoD2 roof bands around 20 and 22 m | Long 12 m-wide spine. Five rows including the lower park level, about 16 m, with a high top band and red pitched roof. Roof over the east setback carries a broad dormer | fixed: 17.8 m eave and 23.7 m main ridge |
| Northwest pavilion | Offset square end of the same outline | Pale projecting end, five wall levels above park grade, its own red hip and small dormer | fixed: 11 × 11 m with a hip to 23.1 m |
| Northeast pavilion | Opposite offset end of the same outline, set about 3.8 m south of the north edge | Red hip visible through the trees, with a transverse ridge and small dormer | fixed: 13.5 × 11.3 m with a hip to 22.7 m |
| Southwest pavilion | Square return at the far end of the west court | Pale projecting end, five levels, prominent red hip and gabled dormer | fixed: 11 × 11 m with a hip to 23.2 m |
| Southeast pavilion | Opposite return, its south face set back about 4 m from the southwest end | Pale end block with an individual red hip, a lower dormer and shallow step in its east wall | fixed: 13.5 × 11.3 m with a hip to 22.7 m |
| West stair projection | Semicircular bulge in the middle of the west outline | Small round tower rising at the back of the open court, with a low red conical roof below the main ridge | fixed: retain the 2.3 m projection and its cap to 20.8 m |
| East shed dormer | Part of the spine's LoD2 roof band | Broad 8 m roof face and a low recessed elevation below it | fixed: a red shed plane above the east setback |
| Northwest and southwest dormers | Roof forms in the west end pavilions | Gabled masses a few metres wide on the end slopes | match: use plain gables on the end hips |
| Chimney banks | Smaller LoD2 roof features | Tall pale strips on the long ridge, with smaller transverse banks on the west hips | fixed: model the four biggest banks as plain masses |
| Roofs beyond the trees | Outside the survey box | Detached red-roofed buildings across Myśliwiecka and beyond the park | not ours: the site stands alone among trees |

## 3. Facade

The park orbits `dom_oficerski_h240.png` and `h300.png` show three
axes per eastern pavilion and three on the recessed spine under the
shed dormer. The end orbits and the leaf-off Mapillary photographs
show smaller twin casements on the west pavilions and wider groups on
the eastern blocks. Use the rhythms below within each plane and leave
the narrow setback returns plain.

| Face | kit_rhythm groups |
| --- | --- |
| East pavilions and spine, north to south | `[1.12, 0.83, 1.12]`, `[1, 1.2, 1, -0.48]`, `[1, 0.9, 1.1]` |
| North, west pavilion and set-back east pavilion | `[-0.72, 1, 1, -0.72]`, `[1.15, 0.8, 0.8, 1]` |
| South, west pavilion and set-back east pavilion | `[-0.66, 1, 1, -0.66]`, `[1.05, 0.83, 1.12]` |
| West outer pavilions, north and south | `[1, -0.36, 1]`, `[1.05, 1, -0.4]` |
| East shed dormer | `[1, 1, 1.1, 1]` |

The rounded stair stands between two plain court ranges, with two pane
columns per court return and two per straight wall beside the stair.
Use Bars.CROSS on the larger casements toward the park and street.
The top wall row uses small mullioned windows. Low west pavilion end
openings have round heads. Model the short south balcony and the strong
horizontal cornice shadow below the smaller upper row. Keep the
lower courses light limestone. Leaves still obscure portions of the
lower court and steps in the 3D capture.

## 4. Roof

Read `dom_oficerski_top.png` as four intersecting red hips and a long
central pitch. Model the three visibly largest dormer masses, one on
each of the west pavilions and the broad east-facing dormer on the main
spine. The court semicircle takes a short faceted red cap. Include the
four biggest plastered chimney banks on the spine and west hips.
The smaller pipes and dormer openings are for the facade pass.

## 5. Colour and material

Use the mapped pale wall `#f1f3f0` and brick-red tiles `#af6156`.
The rusticated base accent is limestone grey `#a39c8e`. Window
frames are grey-beige `#c4bab0` and the rails are charcoal.
Use M_STONE for walls and roofs, M_PANE for the window runs and
M_PAVILION for entry glazing.

## 6. Ground

The driveway enters the open west court. Keep the footprint's perimeter
and the projecting stair solid for collision. The walls reach below
the grade of the park. Keep light off the trees and the court ramp.

## 7. Night and hours

Night check: refs/dom_oficerski/night/dom_oficerski_night_1.jpg 2026-12-01

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| stairwells | west court, round projection | soft warm white | dusk to dawn | kit_stair_strip |
| lobby | west court entry beneath the stair | warm cream | dusk to dawn | kit_lobby |

By day and in rain: Late sun picks out pale west pavilions and the red hips. At dusk the Mapillary view shows a few small amber windows. After rain the stone path catches soft amber from the entry and higher highlights from the roadside lamps.

## 8. Detail level and budget

L2 triangle budget 1800. The pre-build estimate is 1619, with the
separate pavilion and spine roofs included in the base allowance.
Review the top and orbit pairs first, then the day, dusk and night facade
closeups after massing sign-off.

```sh
python3 -I tools/facade_budget.py casement_dressed:88 panes:35 shade:14 canopy:2 balcony_run:3 stair_strip:1:5 --base=365 --budget=1800
```

The phase 2 allowance is 1648 triangles against the signed L2 cap of
1800. It includes the roof accents, trim, lower arches and massing.

```sh
python3 -I tools/facade_budget.py casement_dressed:62 casement:44 panes:40 shade:18 canopy:1 balcony_run:1 stair_strip:1:4 --base=480 --budget=1800
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| spine | long stepped prism with hip | 12 m wide, 17.8 m eave, 23.7 m ridge | north–south centreline | M_STONE white plaster and tile | Deep setback on the court side |
| pavilions | four square or rectangular hips | about 11–14 m wide, ridge 22.7–23.2 m | staggered ends flanking the spine | M_STONE white plaster and tile | Four separate end roofs |
| stair | rounded wall with conical roof | 2.3 m projection, top at 20.8 m | centre of west courtyard wall | M_STONE and M_PANE | Round spine in the open court |
| elevations | kit_casements and kit_round_window at ground | four upper rows and lower level | street, park and court faces | M_STONE and M_PANE | Small white openings within pale bands |
| entry | recessed glass | one passage opening | west court | M_PAVILION | Small warm entry |
