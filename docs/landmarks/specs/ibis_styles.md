# ibis Styles Warszawa Centrum

## 1. Identity

The six-level ibis Styles at Zagórna 1a turns the corner in an L. Its white
envelope is punctuated by tall, staggered graphite window fields, with a
dark glazed ground floor and a flat roof. The short northwest return meets
the Sawicki tenement at its side wall. Tremend designed the 2018 hotel.
[Hotel operator](https://all.accor.com/hotel/A1J0/index.en.shtml) ·
[Architect's project description](https://www.archiconnect.pl/realizations/106938/302151%2Cnowoczesny_hotel_ramie_w_ramie_z_zabytkowa_kamienica_zobacz_ibis_styles_warszawa_centrum.html)

## 2. Massing

3D check: refs/ibis_styles/3dtiles/ibis_styles_top.png 2026-12-01

`python3 -I tools/massing_parts.py 1165,795,1255,891 --heights`. The top and
orbits show excavation on the parcel. The reference manifest dates the
render to 2026-12-03, but the imagery predates the hotel's opening. The
completed outlines below use the mapped plan and finished street views.
The six visible levels give a 19.2 m room-height estimate. Use 19.6 m to the
roof deck for the taller base, with a 0.35 m rim. Take the site origin at the
north corner (1197.4, 818.6), with the long side running southeast. Keep the
stepped west court and the contact with the tenement. The two arms share one
roof plane.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Styles main bar at 1198, 848 | Named eight-corner L, 50 × 36 m envelope, 1085 m², tagged 20.8 m. Six edge cells of LoD2 from the adjacent tenement | Excavation along the southwest side of Budget. Finished Zagórna images show a six-level white bar with a level top | differs: show the completed hotel at 19.6 m and preserve its long mapped outline |
| Styles Zagórna cross-wing | South 16 m of the same outline extends about 22 m west of the long bar | Construction lot at the street. The completed street facade continues around the corner at the same height. The entrance glazing is set slightly back from the white upper face | differs: complete the L at the shared flat roof height, with about 0.45 m ground-floor recess on Zagórna |
| Budget at 1224, 822 | Named 67 × 15 m outline, 20.8 m, major LoD2 deck band at 19 m | Separate six-level white slab east of the forecourt, with dark flat roof, projecting south core and rooftop plant | not ours: ibis Budget at Zagórna 1 |
| Part at 1175, 838 | 17 corners, 378 m², 14.2 m tag. LoD2 roof rises from about 20 to 24 m | Pale masonry tenement with green mansard and exposed gable at the hotel junction | not ours: Kamienica Wojciecha Sawickiego |
| Part at 1167, 849 | Four corners, 60 m², 4.3 m tag, LoD2 roof about 3 m | Small low structure on the far side of the tenement precinct | not ours: separate service structure |

## 3. Facade

On Zagórna, plan ten axes in each of the five guest floors, with
alternating alignments. Start from the photo's grouping of tall paired
fields across neighbouring floors, with a dark spandrel between the two
panes. Use `kit_rhythm` with working weights
`[-0.5, 1, 1, 1, 1, 1.2, 1, 1, 1, 1, 1, -0.5]` and
`[-0.4, 1, 1, 1, 1, -0.4]` around the short return. The current
street photos crop one end, so use the earlier photo-front survey's
10 and 4 axes and verify them during the facade review. Keep the dark fields tall and use
`kit_casements` with `Bars.NONE` and flat graphite `kit_lesenes`.
Join the dark fields in two-storey stacks, with the join shifted up one
floor in alternate bays. Leave a white band where each stack breaks.

On the long Budget-facing drive, continue the five room rows with working
`kit_rhythm` weights `[-0.7, 1, 1, 1, 1, 1, 1, 1, -0.8, 1, 1, 1,
1, 1, 1, 1, 1, 1, 1, 1, 1, -0.5]`. The tree line and adjoining Budget
block the full count in the available views. Carry the same window size
into the courtyard and rear returns, with 70 simple panes across five
floors and a blind party wall at the tenement. No balcony or loggia stacks.
Give the ground-floor Zagórna restaurant wide panes divided by narrow
graphite mullions. Keep the restaurant panes dark at night and the
three separate lobby panes warm beneath the shallow canopy.

## 4. Roof

The flat roof follows the stepped L, with a low white parapet and a muted
grey membrane. The low rim is visible in the completed street views.
`ibis_styles_top.png` shows the site before construction, so plant,
roof finish and any shallow inboard roof steps are unverified. Use a
single quiet deck and leave individual plant units off until an overhead
view establishes their positions.

## 5. Colour and material

Daylight Mapillary frames show an off-white wall `#dddcd5`, deep graphite
spandrels `#45484d`, and nearly black aluminium frames `#1d242b`. Use
blue-grey glass `#667b88` and an inferred cool grey roof `#696b6c`.
Plain building volumes use M_STONE. Guest panes use M_PANE, lobby glass
M_PAVILION, and the green lighting uses M_LAMP.

## 6. Ground

Place the restaurant glazing and recessed entry on Zagórna. Use the taller
3.6 m ground storey for the glazed base. Keep the paved approach between
the hotels and the space at the tenement clear. Collision follows the
base footprint.

## 7. Night and hours

Night check: refs/ibis_styles/night/ibis_styles_night_1.jpg 2026-08-26

Family: edge and crown, neon and letters

Profile: hotel_grid

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| edges | vertical window fields on the eastern corner and adjoining fronts visible from the riverside | vivid green | after dark, cutoff unverified | kit_edge_line |
| flood | wall immediately behind the green vertical lights | soft green, below lit windows | with the edge lights | green wall wash, current kit_flood presets have no green |
| letters | high on the Zagórna corner | pale green | all night, cutoff unverified | plain IBIS text, shared pixel font in M_LAMP |
| lobby | entrance at the foot of the Zagórna facade | warm white | all night | kit_lobby |

By day and in rain: The southwest return takes the late sun. The lobby
glass catches the sky in daylight, and wet Zagórna pavement reflects the
warm entrance and the green edge lights. Lamps and letters sit above warm
guest panes, then the wall wash and the paving.

## 8. Detail level and budget

L2 triangle budget 1900, set before the build. The facade plan is 1641
triangles with the short street return counted separately and the paired
graphite fields drawn as continuous panels. The base allowance covers
shells, roof, lighting strips and lettering.
Use the top and orbit turntable for Phase 1. Use day, dusk, night and
dead-of-night driving-zoom closeups for the facade review.

```sh
python3 -I tools/facade_budget.py casement:165 lesenes:1:99 panes:86 canopy:1 shade:6 --base=255 --budget=1900
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| main bar | flat prism | 50 m long, 19.6 m to deck | parallel to Budget | M_STONE off-white | Long hotel body and stepped rear court |
| Zagórna wing | integral cross-wing over recessed base | 16 m long along the main axis, extends 22 m west | street end | M_STONE off-white | L-shaped street corner and recessed entry |
| roof | flat cap with low rim | 0.35 m rim | both wings | M_STONE grey deck and pale rim | Continuous flat silhouette |
| guest fields | kit_casements Bars.NONE and kit_lesenes | five rows above 3.6 m, roughly 1.35 m wide × 1.6 m high glass | grouped on street and drive sides | M_STONE graphite, M_PANE glass | Staggered graphite window fields |
| rear panes | kit_panes | 70 openings over five floors | court and exposed rear | M_PANE glass | Quieter rear elevation |
| entrance | kit_panes, kit_canopy and kit_lobby | 3.6 m high base, canopy about 3.5 m across | Zagórna | M_PANE storefront, M_STONE dark metal and M_PAVILION lobby | Restaurant and lobby below white mass |
| lights | kit_edge_line and plain pixel letters | thin strips in the dark fields, small high letters | river-facing corner and Zagórna | M_LAMP green | Green night identity |
