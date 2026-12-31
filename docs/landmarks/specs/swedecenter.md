# SwedeCenter

## 1. Identity

A low office and shop slab at Aleje Jerozolimskie 56C, above the railway by
Żelazna. The avenue sees three grey-beige levels, two broad rows of blue
glass, raised ends and a recessed shop line under the long street front.
The 2026 Mapillary run looking east shows the deep ground-level recess and
the higher full-height bays at the ends. [Street approach](https://www.mapillary.com/app/?pKey=1481654063402849), [Railway office exterior](https://www.transport-publiczny.pl/wiadomosci/warszawa-kolejowa-medycyna-przeniesie-sie-do-biurowca-nad-srednica-79369.html)

## 2. Massing

3D check: refs/swedecenter/3dtiles/swedecenter_top.png 2026-12-01

The replacement captures were made on 2026-12-05. The centre of the top and
orbit views falls in a coarse tile. Shape dimensions below come from the
baked OSM outlines, GUGiK LoD2 and the street sequence. The top comparison
has limited evidence for the roof finish and vents.

Survey: `python3 -I tools/massing_parts.py -1931,720,-1782,815 --heights`.
The 132.6 × 42.6 m named envelope is oriented along (0.945, −0.328),
with its northwest anchor at (−1926.5, 770.5). The long three-level slab
is about 11–15 m high, including the shallow rise over the avenue and the
full-height ends. Keep the paved recess long and the northern lane open.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| part at -1929, 746 | h 30.7 m (OSM tag only), 7 corners, 14 x 14 m, 196 m2 | West corner across the lane. Low LoD2 roof inside the footprint. | not ours: corner across the lane |
| part at -1886, 729 | h 24.1 m (LoD2), 55 corners, 16 x 74 m, 983 m2 | Tall housing north of the office in the street context. | not ours: independent northern residential range |
| part at -1798, 747 | h 10.9 m (OSM tag only), 22 corners, 43 x 20 m, 667 m2 | Higher eastern end of the same grey office slab. Three office and ground bands read together. | fixed: retain the full end and a shallow roof to 14.4 m |
| part at -1868, 763 | h 10.9 m (OSM tag only), 4 corners, 19 x 13 m, 241 m2 | North-side roof enclosure within the office outline. GUGiK places the enclosure crest about 3 m above the adjacent deck. | fixed: model the service enclosure above the deck |
| part at -1911, 789 | h 10.9 m (OSM tag only), 12 corners, 43 x 19 m, 659 m2 | Higher western end at the street corner with three visible levels. | fixed: roof falls from about 14.8 m to 13.2 m inboard |
| part at -1858, 786 | h 7.6 m (LoD2), 33 corners, 107 x 43 m, 4301 m2 | Three office and ground bands. Grey roof rises gently toward the avenue, with a long recess at ground. | fixed: rebuild as a shallow roof over the central slab |
| part at -1788, 767 | h 4.3 m (OSM tag only), 5 corners, 2 x 1 m, 2 m2 | Mapillary shows square supports along the east return. The tile does not resolve the individual support. | fixed: include its covered strip in the office scope |
| part at -1792, 756 | h 4.3 m (OSM tag only), 4 corners, 2 x 1 m, 1 m2 | Mapillary shows square supports along the east return. The tile does not resolve the individual support. | fixed: include its covered strip in the office scope |
| part at -1794, 751 | h 4.3 m (OSM tag only), 4 corners, 2 x 1 m, 1 m2 | Mapillary shows square supports along the east return. The tile does not resolve the individual support. | fixed: include its covered strip in the office scope |
| part at -1796, 744 | h 4.3 m (OSM tag only), 4 corners, 2 x 1 m, 1 m2 | Mapillary shows square supports along the east return. The tile does not resolve the individual support. | fixed: include its covered strip in the office scope |
| part at -1798, 739 | h 4.3 m (OSM tag only), 4 corners, 2 x 1 m, 1 m2 | Mapillary shows square supports along the east return. The tile does not resolve the individual support. | fixed: include its covered strip in the office scope |
| part at -1800, 733 | h 4.3 m (OSM tag only), 4 corners, 2 x 1 m, 1 m2 | Mapillary shows square supports along the east return. The tile does not resolve the individual support. | fixed: include its covered strip in the office scope |
| part at -1802, 728 | h 4.3 m (OSM tag only), 5 corners, 2 x 2 m, 2 m2 | Mapillary shows square supports along the east return. The tile does not resolve the individual support. | fixed: include its covered strip in the office scope |
| part at -1828, 781 | h 4.3 m (OSM tag only), 4 corners, 1 x 1 m, 1 m2 | Mapillary shows square supports along the avenue edge. The tile does not resolve the individual support. | fixed: include its covered strip in the office scope |
| part at -1833, 783 | h 4.3 m (OSM tag only), 4 corners, 1 x 1 m, 1 m2 | Mapillary shows square supports along the avenue edge. The tile does not resolve the individual support. | fixed: include its covered strip in the office scope |
| part at -1839, 785 | h 4.3 m (OSM tag only), 4 corners, 1 x 1 m, 0 m2 | Mapillary shows square supports along the avenue edge. The tile does not resolve the individual support. | fixed: include its covered strip in the office scope |
| part at -1844, 787 | h 4.3 m (LoD2), 4 corners, 1 x 1 m, 1 m2 | Mapillary shows square supports along the avenue edge. The tile does not resolve the individual support. | fixed: include its covered strip in the office scope |
| part at -1850, 789 | h 4.3 m (LoD2), 4 corners, 2 x 1 m, 2 m2 | Mapillary shows square supports along the avenue edge. The tile does not resolve the individual support. | fixed: include its covered strip in the office scope |
| part at -1856, 791 | h 4.3 m (LoD2), 4 corners, 1 x 1 m, 0 m2 | Mapillary shows square supports along the avenue edge. The tile does not resolve the individual support. | fixed: include its covered strip in the office scope |
| part at -1862, 793 | h 4.3 m (LoD2), 4 corners, 1 x 1 m, 0 m2 | Mapillary shows square supports along the avenue edge. The tile does not resolve the individual support. | fixed: include its covered strip in the office scope |
| part at -1866, 794 | h 4.3 m (OSM tag only), 4 corners, 2 x 1 m, 1 m2 | Mapillary shows square supports along the avenue edge. The tile does not resolve the individual support. | fixed: include its covered strip in the office scope |
| part at -1871, 780 | h 4.3 m (OSM tag only), 20 corners, 128 x 43 m, 5144 m2 | Overlap under the upper slab. Street photos show a recessed shopfront and a covered pavement strip. | fixed: use the recessed foot under the upper slab |
| part at -1873, 796 | h 4.3 m (OSM tag only), 4 corners, 1 x 1 m, 1 m2 | Mapillary shows square supports along the avenue edge. The tile does not resolve the individual support. | fixed: include its covered strip in the office scope |
| part at -1878, 798 | h 4.3 m (OSM tag only), 4 corners, 1 x 1 m, 1 m2 | Mapillary shows square supports along the avenue edge. The tile does not resolve the individual support. | fixed: include its covered strip in the office scope |
| Roof vents | GUGiK places low individual raised objects along the roof and at both ends. | No usable tile detail. Small grey caps rise above the grey membrane in the open data. | fixed: use representative vent boxes, exact equipment count for review |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| south | Al. Jerozolimskie | 0 | refs/swedecenter/street/map_1428382562296483.jpg | yes | two rows of blue office glass between pale stone bands over a recessed shop base with columns |
| south-west | the corner by Żelazna | 315 | refs/swedecenter_w/street/map_1440944297704761.jpg | yes | taller glass at the corner with a red pharmacy sign over the ground floor |
| south-east | the end towards the car park, seen from the avenue | 45 | refs/swedecenter_e/street/map_1409662870227504.jpg | yes | the higher end with wide glass fields, shop windows below, parked cars beside it |
| east | the car park | 90 | /mnt/project-files/refs/varso/6.jpg | no | an advert wall towards the car park, stepped white skylights on the roof |
| north | the lane behind | 180 | none (Mapillary has only pictures from inside the railway tunnel there) | no | quiet office ribbons, by analogy with the avenue side |

Avenue front, reading east from the corner. Use the working rhythm
`[1.6, 1.6, -0.5, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -0.5, 1.5, 1.5]`.
The wide ends have taller uninterrupted glass fields. Two tiers of
`kit_ribbon` sit above the recessed `kit_shopfront` row and its shaded
soffit. At Żelazna use `[1.4, 1, 1, -0.55, 1, 1, 1.4]` with darker
vertical metal. At the east opening use `[1.2, 1, 1, -0.55, 1, 1, 1.2]`.
The avenue shops are two groups of five, divided by the vestibule. The
square supports stand near the soffit edge on the avenue and east return.
Rear office ribbons are quieter. The avenue's central count is estimated
from overlapping oblique frames.

## 4. Roof

From the GUGiK 1 m height grid, the broad grey deck rises roughly 4 m
across the slab depth. The two end caps intersect that shallow slope.
Since 2026-12-24 (aerial photos): white sawtooth skylights in three stepped rows, blue-clad plant
rooms, ducts and screened chillers on a grey-brown membrane (`#77716a`), and a big generic advert
on the car park's wall (`_swedecenter_roof`, `_swedecenter_banner`). Keep the 19 × 13 m raised enclosure at the north side of the centre and
the isolated low caps across the deck. Use slightly different greys for
the membrane, end caps and vents. The tile top view cannot resolve the
membrane seams.

## 5. Colour and material

Wall and pier mass in warm grey-beige `#b7b4a8`. Accent in blue-grey
`#60798a`. Window frames in charcoal `#333b42`. Roof membrane
`#777d7f` with dull metal housings `#929694`. Use M_STONE for the shell,
M_PANE for the ribbons, and M_PAVILION for the glazed vestibule.

## 6. Ground

Recess the long avenue shopfront behind the columns and keep the pavement
clear. Wall collision follows the recessed ground shell. Use original
generic shop fascia text if sign placement is needed.

## 7. Night and hours

Night check: no night photo (address and building-name searches showed daytime or twilight street approaches), family default

Family: office tower, screens and shop glass

Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | avenue vestibule inside the recess | warm white | all night | kit_lobby |

Use the retail_podium profile for shop panes in the recessed base.

By day and in rain: The avenue-facing grey stone warms in low sun. Wet pavement catches short warm reflections from the vestibule and the occupied shopfronts.

## 8. Detail level and budget

L2 triangle budget 1800, raised to 2300 for the roof of 2026-12-24 (2,155 measured). The plan estimates 1516 triangles including the
shape and roof. Review the massing top and orbit images before building the
day, dusk, night and late facade sheet.

```sh
python3 -I tools/facade_budget.py ribbon:7:23 ribbon:6:8 curtain:4:72 shopfront:12 shade:14 canopy:1 --base=300 --budget=1800
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| foot | recessed prism | to 3.7 m | all wings, back from pavement | M_STONE grey | Continuous covered frontage |
| slab | three joined roof levels | 132.6 × 42.6 m | along the avenue | M_STONE grey-beige | Long horizontal silhouette |
| service | stepped enclosure and vent caps | 19 × 13 m enclosure | north side of main deck | M_STONE grey metal | Local break in long roof |
| avenue | ribbon rows and shop base | two rows over a tall base | south front | M_PANE, M_STONE, M_PAVILION | Glass between pale structural bands |
