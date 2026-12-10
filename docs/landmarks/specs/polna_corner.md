# Polna Corner

## 1. Identity

The 2017 project joins the long, rounded glass office bar at Waryńskiego 3A to
two refurbished buildings. White Polna 40 has a street gable ending in a
pediment, and pale Progi 1 has a pitched street roof and a surviving court
front. The continuous blue-grey office edge and the much lower slate roofs
read together from the Politechnika metro corner.
[Project team account](https://mh-architekci.pl/2020/08/06/polna-40/),
[Construction supervision](https://eastwave.pl/project/polna-corner-warszawa/),
[Street corner](https://www.mapillary.com/app/?pKey=2945053692461995)

## 2. Massing

3D check: refs/polna_corner/3dtiles/polna_corner_top.png 2026-12-01

The reference folder's provenance records the capture on 2026-12-04. The
survey `python3 -I tools/massing_parts.py -699.5,1615,-535,1770 --heights`
covers the whole island between Polna, Progi and Waryńskiego and the street
edges opposite. Both historic project buildings have separate unlabelled
OSM shells. Follow them for the lower wings. The centre of the historic
north LoD2 run falls over its court, so capture the run by centre as well
as by outline. Use the rounded street edge of the office from
(−603.7, 1665.4) south-southwest toward (−613.2, 1721.2).

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Waryńskiego office at −616, 1692 | Named shell, 76 corners, 60 × 25 m envelope, 751 m², h 34 m. Partial LoD2 18–22 m comes from older low runs | Ground plus eight glazed levels, roughly 9 × 3.7 m. Rounded north and south corners, a deeply recessed ground floor on Waryńskiego and a stepped west wall | fixed: use 33.3 m to the office deck and a 4.25 m high recessed base under the east overhang |
| Rear office core and restored court face | West jog in named outline, overlaps older LoD2 coverage | Broad rectangular core projects west beside the courtyard with a lower pale masonry base along its foot | fixed: step the roof outline around the full-height core and retain the restored low court-side mass |
| Mechanical deck | No separate OSM outlines | Grey flat roof, dark inset perimeter screen and pale plant in several groups along its long axis | fixed: include inset screen and grouped plant, highest at about 35.5 m |
| Polna 40 at −628, 1716 | 51 corners, 51 × 25 m envelope, 468 m², h 17.5 m, LoD2 20–22 m | Shop base and four upper levels, pale frontage with wide grey gable and a thin longer courtyard return | fixed: set the street eave at 18.2 m, ridge at 22.2 m and lower the narrow return |
| Progi 1 at −623, 1671 | 76 corners, 24 × 30 m envelope, 492 m², h 14.2 m, LoD2 20–22 m | Pale street range, about five levels including the base. Dark grey pitched street roof with shorter courtyard wings | fixed: 17.0 m eave and 21.2 m ridge with lower courtyard shoulders |
| Inner patio and connecting base | Between the two old outlines and the office | Open inner void over the low shop roof, against the restored courtyard wall. Dark garden deck below the pitched roofs | fixed: retain a one-storey recessed patio deck and the open air above |
| −612, 1624 | h 27.4 m, elevated OSM part, LoD2 25 m | Long block beyond Progi, partly obscuring the northern face | not ours: independent block north of the cross street |
| −611, 1626 | h 4.3 m, overlapping OSM base, LoD2 5 m and 25 m | Low part under that separate long upper block | not ours: north block base |
| −682, 1647 | h 27.4 m, LoD2 29–31 m | High corner tenement across the fork in Polna | not ours: outside the island |
| −651, 1674 | h 24.1 m, LoD2 23–25 m | Grey-roofed taller tenement at the island's northwest point | not ours: older west block beyond the project party wall |
| −649, 1697 | h 17.5 m, LoD2 20–22 m | Long, red-roofed Polna frontage on the west side of Polna 40 | not ours: adjoining tenement with its own red roof |
| −641, 1683 | h 14.2 m, LoD2 20–22 m | Narrow green-roofed court building just west of the party wall | not ours: wing in the western court |
| −670, 1635 | h 14.2 m, LoD2 17 m | Lower court wing behind the ornate northwestern tenement | not ours: north of Progi |
| −644, 1643 | h 17.5 m, LoD2 20–22 m | Narrow residential range opposite the edge of the island | not ours: north of Progi |
| −549, 1653 | h 20.8 m, LoD2 20–21 m | Small part of the north-end residential frontage across Waryńskiego | not ours: east block |
| −560, 1680 | h 17.5 m, LoD2 20–21 m | Tall flat-ended frontage on the opposite side of Waryńskiego | not ours: east block |
| −565, 1704 | h 17.5 m, LoD2 20–21 m | Narrow adjoining east-side range | not ours: east block |
| −536, 1702 | h 20.8 m, LoD2 19 m | Rear block beyond the Waryńskiego frontage | not ours: east block |
| −546, 1730 | h 14.2 m, LoD2 20–22 m | Pale residential corner farther down the east side | not ours: east block |
| Bazar Polna at −697, 1725 | h 7.6 m, OSM only | Detached low grey-roofed market across Polna, with the tall glazed IBC farther south | not ours: companion site bazar_polna and an independent office beyond it |

## 3. Facade

Eight glazed rows over a recessed shop and lobby base. Along Waryńskiego
from north to south use `kit_rhythm` units
`[0.65, 0.85, 1, 1, 1, 1.15, 1, 1, 1, 1.2, 1, 1, 1, 1, 1, 0.9, 0.75, 0.65]`:
count the curved ends as narrower fields and split each principal field
into slender mullions only where it reads at driving scale. Use
`[0.75, 1, 1.15, 1.15, 1, 0.75]` on the rounded Polna return and
`[0.85, 1, 1, 1, 0.85]` on the Progi return. Carry dark ribbon
spandrels around both turns. Use `kit_curtain` panels on the longer facets
and a plainer window grid on the courtyard side of the dark core.

On Polna 40, use `[0.95, 1, 1, 1.05, 0.95, 1, 1, 0.95, 1, 0.9]` along
Polna and `[1, 1, 1, 1]` on the pediment end. Put four rows of dressed
casements between the flat pale bands. On Progi 1 use
`[0.8, 1.55, 0.75, 1.05, 0.85, 1.05, 0.75, 1.55]` from west to east.
Read the wide bays as grouped sashes and the tight ones as singles.
Set the gateway under the wider middle group and use plain panes in
the courtyard returns. Reserve the real stone heads for the prominent
upper street rows.

## 4. Roof

In `refs/polna_corner/3dtiles/polna_corner_top.png`, the office deck
runs nearly north–south and has a darker recessed technical enclosure
with light ventilation trunks and several separate plant blocks.
Keep the west projection distinct. Polna 40 has a long zinc-grey gable
on the diagonal frontage and a narrow grey pitched wing along the court.
Progi 1 has a dark slate street gable parallel to Progi with low ridges
and shoulders to the south. The green and red roofs in the western part
of the photo belong to the neighbouring houses.

## 5. Colour and material

Set the office wall field to blue-green grey `#52656f`, accent spandrel
and roof screen to charcoal `#303a41`, and frames to muted aluminium
`#9aa9ac`. Use pale warm plaster `#dad6c9` on Polna 40, slightly
cooler pale plaster on Progi 1, and a medium-grey plinth. Use zinc
`#606a75` and darker slate `#4e555f` on the old roofs. Use M_STONE
for the envelope and bands, M_PANE for office glazing, and M_PAVILION
for the ground-floor entrance.

## 6. Ground

Keep the lower office wall set back behind the overhead glass volume so
the sheltered pavement stays clear to the metro steps. Put the office
entry under that overhang. Preserve the separate old street doors to Polna
and Progi and the low shop roof under the patio. Use the generic word
BIURA and a small lit KAWA sign for the retail bay. Fit collision to the
ground-level shells and keep the metro access clear.

## 7. Night and hours

Night check: refs/polna_corner/night/polna_corner_night_1.jpg 2026-11-28

Family: office tower, screens and shop glass

Profile: office_rows

The 16:59 Waryńskiego capture shows a dark upper envelope, very small white
points at repeated bays and the brighter glazed ground floor. Two groups of
glazing on Waryńskiego and one on the Progi return follow office hours.
The remainder of the office envelope reads as dark glass at night.
[Mapillary night view](https://www.mapillary.com/app/?pKey=1131542863114516)

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | recessed Waryńskiego entrance | warm neutral white | dusk to dawn | kit_lobby with M_PAVILION |
| letters | café window under the southern third of the Waryńskiego overhang | soft warm orange | dusk through evening | kit_letters with M_LAMP |
| edges | tiny points sampled across six Waryńskiego floor bands, seven per band | subdued cool white | dusk to dawn | short M_LAMP marks in the band plane |

By day and in rain: The street glass reflects cool sky while low afternoon sun warms
the pale Polna front. After rain the warmer lobby and retail glass reflect below the
overhang, with small cool points above.

## 8. Detail level and budget

L2 triangle budget 2850, set from the initial estimate of 2638. The
count with both signs and 42 small light points is 2698, including 460
for the massing and light points. Review the three silhouettes in the
turntable, then check the street corners and night rows in phase 2.

```sh
python3 -I tools/facade_budget.py ribbon:8:18 ribbon:8:6 ribbon:8:5 ribbon:8:12 casement_dressed:88 panes:42 shopfront:10 shade:20 gateway:1 chimney:6 letters:1:45 --base=460 --budget=2850
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| office | chamfered stepped prism and recessed base | 60 m bar, 33.3 m roof | Waryńskiego | M_STONE blue-grey | Rounded ends and upper envelope over the pavement |
| core | projecting west bay | about 9 m long, projecting about 5 m | above the inner court | M_STONE charcoal | Steps the rear wall and the roof outline |
| roof | flat deck and screen around plant boxes | plant to about 35.5 m | office roof | M_STONE grey metal | Long technical roof with light plant |
| polna40 | gabled frontage and narrow return | 18.2 m street eave, 22.2 m ridge | south along Polna | M_STONE plaster and zinc | White end pediment against the glass office |
| progi1 | pitched frontage and short court returns | 17.0 m eave, 21.2 m ridge | north along Progi | M_STONE plaster and slate | Lower old street roof behind the office |
| patio | one-storey prism with garden deck | 3.7 m above ground | between Progi 1 and Polna 40 | M_STONE muted green-grey | Open air above the inner court |
| fronts | kit_curtain, kit_casements and kit_gateway | eight office rows, four old upper rows | Waryńskiego, Polna, Progi | M_PANE and M_STONE | Dark bands beside dressed plaster |
| base | kit_shopfront, kit_lobby and kit_letters | recessed street level | Waryńskiego | M_PAVILION and M_LAMP | Bright ground-floor entry and a small café sign |
