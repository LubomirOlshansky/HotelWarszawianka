# Kamienica Księży Misjonarzy

Krakowskie Przedmieście 1, west side of the street between Holy Cross and Pałac Zamoyskich,
facing east. Its mapped ring is x −469.5 to −443.2 and z −507.0 to −463.9. Site
`kp_nowy_swiat_69` in `game/scripts/landmarks/kp_zamoyski.gd`. The game key uses the brief's
label. The University lists the Institute at Krakowskie Przedmieście 1 and the palace at Nowy
Świat 67/69. [University building entry](https://budynki.bon.uw.edu.pl/dostepnosc-budynku/43)

## 1. Identity

Pinkish rusticated shop base with arched heads, yellow stucco across two floors with stone-framed
casements, and a brown roof with two visible dormer rows, one on each pitch.

## 2. Massing

3D check: refs/kp_south/3dtiles/kp_south_top.png 2026-12-26, with the close h080 and h170 views.

| Volume | Map | 3D view | Verdict |
| --- | --- | --- | --- |
| House | `buildings[142]`, 8 points, about 41 × 15 m | Trapezoidal street house set against the church and palace | Match. Four principal corners keep both oblique party walls. The eaves are 12.45 m high. |
| Roof | LoD2 bands near 14 and 16 m | Brown long ridge and short hips, dormers on both slopes | Match. The main ridge reaches 16.72 m. Nine dormers stand on each long pitch. |
| Holy Cross and palace | Separate rings adjoining both short sides | Church to the north and taller sheet hip to the south | Not ours. The two party ends meet the adjoining sites. |

## 3. Facade

| Side | Faces | View | Photo | Hero | Shows |
| --- | --- | --- | --- | --- | --- |
| East | Krakowskie Przedmieście | 90 | Street View, 2021-08, refs/kp_sv/streetview/x434_z479_h270_2021-08.jpg and Street View, 2024-08, refs/kp_sv/streetview/x396_z477_h320_2024-08.jpg | yes | Pinkish joints curl around the rounded heads. Larger arched gateway, taller hooded first-floor casements and a short upper row. Gabled dormers stand above the eave. |
| West | Garden | 270 | none (3D view h080 and h090 show the garden side.) | no | The two upper rows, an arched entry and a second dormer row. Continue the visible openings through the tree-screened part. |
| North and south ends | Party walls | 180 | none (the adjoining masses and roof hips are visible in 3D view h170.) | no | Short, angled walls meeting the church and palace. |

Both long sides carry nine axes. `kit_rhythm` uses `[1.02, 1, 1, 1, 1, 1, 1.17, 1, 1]` across
most of the wall, with a wider ground arch toward the church.

## 4. Roof

Dark brown roof with low hipped ends, eighteen pale gabled dormers and three small rendered
chimneys toward the garden pitch. The dormers rise above the tile and return into the slope.

## 5. Colour and material

Yellow stucco `#dac089`, pale pink base `#cdb2a5`, dark sand stonework `#a79478` and a grey
plinth. The warm timber and pale upper casements frame smoked glazing. Brown tile is `#76544b`.

## 6. Ground

The stone base extends into the pavement terrain. Collision follows the four principal walls.
The gateway and shops sit in solid backing stone.

## Night and hours

Night check: no night photo (the supplied house photographs show only daylight), family default.
Family: screens and shop glass
Profile: public_dark

| Element | Where | Colour | Hours | Kit call |
| --- | --- | --- | --- | --- |
| lobby | The two glazed street-side arches beside the entry group | warm white | dusk to dawn | `kit_round_window` with `M_PAVILION` |

By day and in rain: the upper stucco warms in low sun. The glazing catches the sky and the warm
shop glass reflects on the paving at dusk.

## 7. Detail level and budget

L2, triangle budget 2100. The roof and street front take most of the geometry. The full row's
budget is 7800 across two sites.

## 8. Parts table

| ID | Shape | Size | Position | Material | Feature |
| --- | --- | --- | --- | --- | --- |
| shell | trapezoidal wall ring | about 41 × 15 × 12.45 m | mapped footprint | M_STONE | yellow upper storeys |
| street_base | courses and arched glazing | nine axes | street and garden ground floor | M_STONE, M_PANE and M_PAVILION | pink ground floor |
| casements | stone-framed windows | nine on each storey | east and west upper walls | M_PANE and M_STONE | two different upper rows |
| tile | hipped roof | 4.27 m rise | above the main cornice | M_STONE | brown roof |
| dormers | casements in gabled cheek shells | eighteen at 1.38 m wide | one row per pitch | M_STONE and M_PANE | dormered roof |
