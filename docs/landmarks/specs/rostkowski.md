# Kamienica Stanisława Rostkowskiego

## 1. Identity

At Aleje Jerozolimskie 99 two projecting five-axis front houses flank
a low gate range and an open forecourt. Tall corner oriels and the
smaller rear court distinguish the Arthur Gurney tenement. Use the
simplified roofline visible in the 2026 Mapillary photographs.
[Warsaw University of Technology, figures 1-46 through 1-48](https://www.arch.pw.edu.pl/content/download/6062/35771/file/Studia%20do%20dziejow_tom%204.pdf#page=42)

## 2. Massing

3D check: refs/rostkowski/3dtiles/rostkowski_top.png 2026-12-01

The 2026-12-03 retry resolves coarse terrain over the parcel in the
top and all eight orbits. Read the two courts and transverse ranges
from the published plan and the forecourt heights from the 2026
street photos. The current back roof pitches, exact setbacks and
construction state need a sharper aerial. The survey is
`python3 -I tools/massing_parts.py -1855,798,-1750,919 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Named tenement and two yards | 12-corner shell at −1810, 847, 65 × 33 m, 2155 m², h 24.1 m. GUGiK lacks the building itself | Capture coarse. Published measured plans show a street forecourt, two transverse ranges and an enclosed rear court | fixed: open both yards and preserve the named party lines |
| East street house and oriel | East side of the named shell | Oblique Mapillary shows six main levels, the chamfered raised oriel and a recessed roof behind the cornice. Six storeys at 3.2 m give 19.2 m before allowance for the unusually tall floors and raised ground. The survey records 3.72 m floor-to-floor in the historic front | fixed: 22 m main cornice, projecting upper oriel and 25.5 m simplified roof |
| West street house and oriel | West side of the named shell | Mirrored shoulder on the street view and survey plan. Scaffold obscures one front in the May 2026 frames | fixed: keep the mirrored oriel and a separate setback roof to 25.5 m |
| First crosswing | Same shell behind the forecourt | A two-axis rear focal wall closes the forecourt and the published section shows a separate roof | fixed: keep a full-height crosswing and dark pitched roof |
| Rear side ranges | Same shell behind the first crosswing | The surveyed plan shows two narrow side runs enclosing the second court | fixed: 21 m side eaves and shallow roof profiles |
| Second crosswing | Same shell at the south end | Surveyed rear building has six levels and a lower ridge | fixed: 21 m rear eaves and a low brown-grey ridge |
| Gate and low shops | Within the north edge of the shell | A separate one-storey stone range with a terrace faces the avenue | fixed: add the 4.4 m gate range below the open forecourt |
| West block at −1840, 864 | 41 corners, 1226 m², h 20.8 m, GUGiK roofs 23–27 m | Neighbour west of the forecourt, with separate bay windows and its own roofline visible in the street obliques | not ours: west plot and its own LoD2 range |
| Prima Court at −1793, 905 | 21 corners, 597 m², h 24.1 m, GUGiK roofs up to 29 m | Separate south building at the end of the block | not ours: Nowogrodzka 68 and its own grounds |
| Northeast part at −1759, 807 | 22 corners, 55 m², h 24.1 m, OSM only | Indistinct at the northeast edge of the survey | not ours: footprint outside the named property |
| Southeast part at −1777, 885 | 8 corners, 133 m², h 14.2 m, GUGiK roof 14 m | Lower building east of the rear range | not ours: separate southeast volume |
| Southeast part at −1771, 878 | 5 corners, 58 m², h 6 m, GUGiK roof 5 m | Small adjoining roof beside the previous part | not ours: separate service structure |
| East part at −1790, 845 | 6 corners, 271 m², h 5 m, lower GUGiK roof | Narrow low roof alongside the east party line | not ours: belongs to the adjoining plot |
| Southwest part at −1837, 903 | 4 corners, 84 m², h 4.3 m, low GUGiK band | Low structure in the block behind the tenement | not ours: outside the southwest corner |

## 3. Facade

The mirrored street halves use five axes each,
`[1, 1, 1, 1.2, 1.2]` and `[1.2, 1.2, 1, 1, 1]`. On the two
forecourt returns use ten axes, `[1.2, 1, 1, 1, 1, -0.8, 1, 1, 1, 1]`
from the avenue toward the crosswing, with the narrow stair bay at
axis six. The transverse wall has a wide pair `[1.2, 1.2]`.
Counts derive from the survey and Mapillary photos 3397302373806913
and 1205068495111960. Match the pale window surrounds, stone heads
and chamfered oriels and reserve regular bare panes for secondary
yard faces. Place the court-side balconies in crossing groups at
axes three and four and seven and eight. Use the shallow stone gate
range and arched shopfronts at avenue level.

## 4. Roof

Keep two lower, setback charcoal street roofs behind the front oriels
and the postwar gables. The first crosswing follows the higher
historic range. Give the older rear crosswing a low gable and
its flanking wings dark shallow mono-pitches. Final roof details await
a clearer top. Current street photos show the two forecourt shoulders
and a reduced roofline.

## 5. Colour and material

Use pale warm plaster `#cec4ac`, weathered ochre-grey plinth
`#8b7b61` and pale ash window frames `#f0eee4`. The sheltered
court walls are a little darker and the roof is grey-brown
`#595957`. Use M_STONE and M_PANE, including the door pane on the
closing lobby schedule.

## 6. Ground

The single-storey gate block stands at the pavement with a low
balustrade and shop openings. The open forecourt retains the map
grade. The passage runs between the shops. The second arch is on the
first crosswing, with the glazed door on the gatehouse's inner face.

## 7. Night and hours

Night check: refs/rostkowski/night/rostkowski_night_1.jpg 2020-10-23

Family: residential grid, screens and shop glass

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | recessed arch and glazed entry on the inner gatehouse at avenue level | muted warm cream | dusk to late evening, inferred from evening photo | kit_lobby with closing schedule |
| stairwells | narrow interior return axes by the landings | muted cream glazing | all night, design assumption | kit_stair_strip with kit_night("glass_lantern") |

By day and in rain: The late sun brings out the stacked oriels and paving. The rainy avenue photo shows strongest reflections from street and shop lights, with few upper windows visible.

## 8. Detail level and budget

L2 triangle budget 3000. Pre-build estimate 2736, including the
two courts, roof masses and an allowance for the entrance lights.

```sh
python3 -I tools/facade_budget.py tenement_window:24 casement_dressed:72 casement:40 panes:108 balcony_run:18 shopfront:4 gateway:2 shade:15 chimney:6 --base=410 --budget=3000
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| fronts | two chamfered street houses and setback roof masses | 22 m cornice, 25.5 m roof | avenue side | M_STONE plaster and charcoal roof | Twin shoulders framing the sky |
| front court | open forecourt above low gate | about 13 m clear across | street end | M_STONE gate | Horseshoe opening above gate |
| crosswing | solid cross range with roof | about 12 m deep | between courts | M_STONE | Divides the two courts |
| rear ranges | two side runs and low-roof crosswing | 21 m eaves | south half | M_STONE brown-grey roof | Enclosed rear court |
| street dress | paired bays, stone heads, oriels and balconies | five upper rows | both front halves and forecourt returns | M_STONE and M_PANE | Layered stone street front |
| entry | gate, shop windows and light | one storey | avenue edge | M_STONE and M_PANE | Low gateway and night threshold |
