# Park Avenue and the ITLIMS context

## 1. Identity

Park Avenue at Wspólna 70 is the L-shaped JSK office project with a
seven-level street wing and a fifteen-level glass tower. A deep glazed
foot sits beneath a pale overhanging stone face. The tower has a
projecting western strip, flat upper terraces and a service crown.
[Architect](https://jskarchitekci.pl/projekty/biurowe/park-avenue,42), [Owner](https://parkavenue.com.pl/)

The named ITLIMS institute is about 500 m south of Park Avenue, at
Niepodległości 222. The university identifies Gmach Lotniczy, Gmach Nowy
Lotniczy and Gmach Aerodynamiki as its three interconnected buildings.
The existing landmark sites for these buildings already reproduce that
block. [University campus](https://www.pw.edu.pl/kampus/gmach-lotniczy)

## 2. Massing

3D check: refs/park_avenue/3dtiles/park_avenue_top.png 2026-12-01

The new 2026-12-05 views show a coarse tile over the office. The architect,
supplier roof photograph and street frames establish the height hierarchy,
terrace and base. Use the six OSM parts and the named L envelope to set the
masses. The tower reads at about 55.5 m from 15 × 3.7 m, with plant to
59 m. The street wing reads at 26 m for seven storeys. Set the stone body
about 1.8 m over the glazed foot. The frame starts at (−1324.3, 945.7)
along (0.939, −0.345).

Survey: `python3 -I tools/massing_parts.py -1335,873,-1238,963 --heights`.
The ITLIMS context was surveyed separately with
`python3 -I tools/massing_parts.py -1320,1330,-1125,1520 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| part at -1264, 908 | h 60.0 m (OSM tag only), 10 corners, 46 x 12 m, 425 m2 | Raised grey service crown set back in the middle and expanding near both ends. Tile detail is missing. | fixed: express the stepped mapped service crown to 59 m |
| part at -1270, 911 | h 60.0 m (OSM tag only), 4 corners, 14 x 2 m, 32 m2 | Narrow western projection on the tall glass wing. | fixed: retain the west projection through the main tower height |
| part at -1264, 913 | h 55.0 m (OSM tag only), 10 corners, 47 x 12 m, 572 m2 | Fifteen-level long glass tower along the east end of the L. 15 × 3.7 m gives 55.5 m. | match: set main top at 55.5 m |
| part at -1299, 944 | h 30.0 m (OSM tag only), 4 corners, 44 x 10 m, 449 m2 | An inset roof area over the west end of the seven-level wing. The architect identifies a roof terrace here. | fixed: keep the deck level and use low setback plant rather than an extra office floor |
| part at -1276, 936 | h 26.0 m (OSM tag only), 7 corners, 74 x 13 m, 873 m2 | Seven-level stone wing along the street at about 25.9 m. It returns to the tower at the east end. | match: model the low wing at 26 m |
| part at -1285, 946 | h 19.0 m (OSM tag only), 4 corners, 74 x 2 m, 122 m2 | The street face overhangs the shop line by about 1.8 m in the architect description. | fixed: make the projection continuous above recessed ground |
| part at -1256, 963 | h 14.2 m (LoD2), 10 corners, 71 x 10 m, 710 m2 | Opposite masonry range reflected in the podium glass. The east end is visible at the edge of the tile gap. | not ours: separate southern street frontage |
| part at -1240, 884 | h 4.3 m (OSM tag only), 4 corners, 6 x 5 m, 32 m2 | Small structure northeast and beyond the named outline. | not ours: northeast of the tower |
| part at -1328, 923 | h 4.3 m (OSM tag only), 4 corners, 5 x 2 m, 13 m2 | Small structure northwest in the hotel grounds. | not ours: hotel-side ground fixture |
| Park terrace and plant | Separate upper footprint and an inset roof band in OSM. | The architect confirms planted terraces on both wings. The HVAC supplier shows low equipment banks. | fixed: separate the grey service block and stepped open decks |
| ITLIMS aviation buildings | Named aggregate 500 m south at −1250, 1422. Three underlying named outlines. | Avenue teaching wing and hangar, gateway and lower rear aerodynamics ranges. Eastern part resolves in the separate ITLIMS top view. | match: existing pw_lotniczy, pw_nowy_lotniczy and pw_aerodynamiki own the whole institute |

The separate ITLIMS context is at `refs/park_avenue/itlims/3dtiles/itlims_top.png`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| part at -1169, 1340 | h 24.0 m (OSM tag only), 6 corners, 16 x 15 m, 246 m2 | Tall separate building at the upper survey edge. | not ours: north campus neighbour |
| Gmach Elektrotechniki at -1215, 1385 | h 20.8 m (LoD2), 40 corners, 77 x 77 m, 2450 m2 | Pale courtyard ranges east of the hangar. | not ours: Gmach Elektrotechniki |
| Gmach Aerodynamiki at -1225, 1474 | h 14.2 m (OSM tag only), 14 corners, 44 x 25 m, 1069 m2 | Low grey hall and taller laboratory bar at the tile boundary. | match: covered by the existing pw_aerodynamiki site |
| Gmach Fizyki at -1142, 1389 | h 14.2 m (LoD2), 41 corners, 48 x 59 m, 2340 m2 | Large square hipped hall with roof block beyond the tile gap. | not ours: Gmach Fizyki |
| Gmach Lotniczy at -1251, 1440 | h 14.2 m (LoD2), 18 corners, 58 x 61 m, 1466 m2 | Shallow avenue hip over a low court return. West face blurred. | match: covered by the existing pw_lotniczy site |
| Gmach Nowy Lotniczy at -1262, 1382 | h 14.2 m (OSM tag only), 20 corners, 58 x 34 m, 1667 m2 | Higher avenue wing, lower hangar and gateway. West face blurred. | match: covered by the existing pw_nowy_lotniczy site |
| part at -1177, 1491 | h 14.2 m (LoD2), 52 corners, 58 x 41 m, 1244 m2 | Eastern institutional range beyond aerodynamics. | not ours: separate campus teaching block |
| Muzeum Politechniki Warszawskiej at -1223, 1503 | h 7.6 m (OSM tag only), 12 corners, 14 x 15 m, 196 m2 | Small masonry museum with its own roof. | not ours: existing museum at the south end |
| part at -1170, 1376 | h 4.3 m (LoD2), 4 corners, 19 x 7 m, 135 m2 | Small part with no individually resolved elevation in the tile views. | not ours: survey context outside the three existing site footprints |
| part at -1230, 1425 | h 4.3 m (LoD2), 6 corners, 26 x 2 m, 39 m2 | Small part with no individually resolved elevation in the tile views. | not ours: survey context outside the three existing site footprints |
| part at -1232, 1356 | h 4.3 m (OSM tag only), 5 corners, 10 x 6 m, 57 m2 | Small part with no individually resolved elevation in the tile views. | not ours: survey context outside the three existing site footprints |
| part at -1234, 1427 | h 4.3 m (LoD2), 4 corners, 5 x 3 m, 12 m2 | Small part with no individually resolved elevation in the tile views. | not ours: survey context outside the three existing site footprints |
| part at -1252, 1469 | h 4.3 m (LoD2), 4 corners, 9 x 5 m, 41 m2 | Small part with no individually resolved elevation in the tile views. | not ours: survey context outside the three existing site footprints |
| part at -1151, 1462 | h 4.0 m (OSM tag only), 19 corners, 2 x 2 m, 4 m2 | Small part with no individually resolved elevation in the tile views. | not ours: survey context outside the three existing site footprints |
| part at -1284, 1336 | h 3.0 m (OSM tag only), 6 corners, 3 x 3 m, 8 m2 | Small part with no individually resolved elevation in the tile views. | not ours: survey context outside the three existing site footprints |
| part at -1203, 1448 | h 2.0 m (OSM tag only), 4 corners, 5 x 4 m, 20 m2 | Small part with no individually resolved elevation in the tile views. | not ours: survey context outside the three existing site footprints |

## 3. Facade

Use pale stone over the tall Wspólna glass strip. The working grouped
street rhythm is `[2, 2, 2, 2, 1, -0.5, 2, 2, 2, 2, 1, 2, 2, 2, 2, 1]`.
Use lean casements between stone piers above a recessed ground-floor
ribbon of glass, broken at the service seam. Shade beneath the overhang.
At the lower tower, the west face divides into three forward-facing
groups around the projection and the entry. From its street end they
are `[2, 2, 2, -0.5, 3, 3]`, `[2, 2, -0.5, 3, 3]` and
`[3, 3, -0.5, 2, 2, 2]`. The short ends use `[1, 1, 1.5, 1.5, 1, 1]`.
These groupings approximate the 1.35 m modules and visible dark fins.
The upper shaft uses the shared dark glass skin. The conventional rear
grids are quieter. [Wspólna base](https://www.mapillary.com/app/?pKey=531026535528544), [Facade supplier](https://news.cision.com/wicona/r/wicona-aluminium-systems-combine-flexibility-with-high-performance-at-park-avenue-in-warsaw,c3031495), [Park Avenue owner](https://parkavenue.com.pl/)

## 4. Roof

Use flat slate-grey decks and a short recessed dark service crown. The
lower wing opens into a planted terrace, with an inset west volume at
30 m in the plan. The upper wings carry the remaining equipment and
terrace edges. The ventilation supplier shows low rectilinear plant.
Keep broad muted surfaces for the game view. Precise plant spacing can
be checked against a clearer overhead. [Ventilation supplier's roof view](https://www.klimor.com/en/files/page_files/131/katalog-referencji-klimor-2019.pdf#page=25)

## 5. Colour and material

Wall and tower field in deep blue-grey `#415361`. Accent in pale grey
stone `#c5c1b6` on the street wing. Window frames in charcoal
`#222b31`. The terrace membrane is grey `#72787b`, with a muted
olive-green planter surface. Use M_STONE for the massing and roof and
M_PANE for local glazing. The upper-shaft facade plan uses M_SKIN.

## 6. Ground

Recess the Wspólna shop wall 1.8 m. Follow the tower's glazed west entry
and leave the hotel-side forecourt outside the collision ring. If the
lettering needs a focal point, use the parody name “Park Arcade”.

## 7. Night and hours

Night check: no night photo (architect, supplier and leasing results showed daylight exterior views), family default

Family: office tower

Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | tall recessed west-side entrance | warm white | all night | kit_lobby |
| aviation | both ends of the high roof | steady red | all night | kit_aviation |
| letters | small west entry fascia, Park Arcade | warm white | dusk to 01:00 | kit_letters with M_LAMP |

The letters share the city lamps' dusk-to-dawn schedule. Their 01:00
cutoff needs a separate shared schedule.

By day and in rain: Low sun warms the stone above Wspólna. The tower glass takes the blue sky, and wet paving carries a warm lobby reflection under the dark upper floors.

## 8. Detail level and budget

L2 triangle budget 2200. Pre-build estimate 1922. The shaft uses the shared
skin allowance. Review the top and orbits before proceeding to the four
night and day facade rows.

```sh
python3 -I tools/facade_budget.py curtain:6:60 ribbon:6:44 shopfront:14 shade:11 lesenes:1:38 --base=400 --budget=2200
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| street wing | raised prism over recessed base | 74 × 15 m, 26 m high | Wspólna | M_STONE pale stone | Heavy street wall above the glazing |
| tower | narrow prism with west projection | 47 × 12 m, 55.5 m high | east end of wing | M_STONE for shape, M_SKIN for planned glazing | Tall second arm of the L |
| crown | stepped service enclosure | to 59 m | tower top | M_STONE dark metal | Flat top with both ends wider |
| terrace | flat inset deck and low volume | west plant top 30 m | Wspólna wing | M_STONE grey and low green | Terrace above the lower wing |
| entry | recessed glazing | tall ground bay | west forecourt | M_PAVILION | Warm door below dark glass |
