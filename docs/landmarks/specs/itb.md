# Instytut Techniki Budowlanej

## 1. Identity

The office and laboratory building at Filtrowa 1 is a long cream slab with
lower ends, dense rows of square windows and a blind west gable bearing the
blue ITB monogram. The institute identifies four above-ground levels, a
raised ground floor and an entrance at stair B. The barrel-roof testing hall
is a separate building in the same complex.
[ITB accessibility declaration](https://bip.itb.pl/declaration/download)

## 2. Massing

3D check: refs/itb/3dtiles/itb_top.png 2026-12-01

The local Tiles source log dates the capture to 2026-12-03. Read it alongside
the west gable photo and `python3 -I tools/massing_parts.py -1140,1689,-956,1780 --heights`.
The west end of the named ring begins at (−1125.2, 1699.3). Its long axis points
east-southeast along (0.99936, 0.03576). Model the 151 m administrative range
and the mapped foot of its south connector.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| ITB central range | Named 12-corner ring, 1945 m² with connector. Tag 14.2 m, LoD2 deck 17 m | Three rows on a high basement, fourth row set back below a straight dark grey roof over the middle 115 m | fixed: body at 12.6 m and recessed fourth storey to 16.4 m |
| West end | West end of named ring, LoD2 about 13 m | Three levels × 3.7 m plus exposed plinth, blank gable with small vents, flat grey end roof | match at 12.6 m |
| East end | East end of named ring, LoD2 about 13 m | Lower flat light-grey end before the separate east volume | match at 12.6 m |
| West rooftop housing | Part of the LoD2 19 m band | Broad grey transverse block over the western half, with a shallow pitch | match at 19.3 m |
| East rooftop housing | Part of the same LoD2 19 m band | Second broad grey block near the lower east shoulder | match at 19.3 m |
| Roof monitors | Narrow ridges along the 17 m band | Long narrow runs between and beside the two plant blocks | fixed: three slim runs to 17.6 m |
| South connector | Narrow spur at the 100 m mark, within named ring | Low flat link leads from the south face toward the testing hall | fixed: stop the 8.1 m connector at the end of the mapped spur |
| Focus wall at −1081, 1732 | 67 × 1 m sliver, h 49.4 m with 8 m minimum | Edge of the tall glazed Focus complex across the alley | not ours: Focus wall |
| Focus base at −1081, 1732 | 6 × 0.5 m sliver, h 8 m | Base beneath the same glazed face | not ours: Focus base |
| East part at −963, 1713 | 24 × 13 m university outline, h 7.6 m, distinct LoD2 run | Dark flat-roofed part continuing east of the pale ITB end toward Rektorska | not ours: separate mapped university block |
| Testing hall | Beyond the southern coverage of the named map ring | Repeated grey barrel shells south of ITB, with a separate low roof at the far end | not ours: separate testing hall south of the named office block |
| Focus | Named outline south of the game boundary | Equipment-filled U-shaped roof west of the testing hall | not ours: independent office complex |
| Rektorska 4 | Beyond the named ITB slab | Long equipment-filled roof east of the testing hall | not ours: separate university building |
| Stołówka Centralna | Named outline north of ITB | Low slab with a row of square skylights | not ours: separate site in this row |
| ITC | Separate model north of the canteen | Two taller wings around a roofed court | not ours: existing ITC site |

## 3. Facade

The Filtrowa face has three rows of deep square recesses above the narrow
basement lights. Read the run from west to east in groups of 7, 12, 12 and
7 pairs of sashes separated by blind stair divisions. Use
`kit_rhythm` with `[7 × 1, -0.65, 12 × 1, -0.85, 12 × 1, -0.65, 7 × 1]`
where the multiplication indicates repetition. Use `kit_casements` with
one pale vertical mullion and a shaded recess. Two `kit_ribbon` runs on the
setback street floor carry about 36 smaller panes. Use a regular pane grid along the
service face with the connector interrupting the bottom two rows. The west
gable has the big blue ITB mark on its ivory half and two narrow columns of
nine vents on its warmer half. Use small square recesses and leave the east
end mostly blind.
[West gable and Filtrowa facade, Balbina](https://fotopolska.eu/2939407,foto.html)

## 4. Roof

The top Tiles view shows flat grey shoulders at both ends. Above the
main grey deck sit two broad, shallow transverse caps near u=42 m and
u=98 m, and narrow lower monitors between and beside them. Keep the
service connector's flat roof below the shoulders. Use charcoal membrane
on the upper deck and slightly lighter grey on the shoulders.

## 5. Colour and material

Use cream plaster `#ccc3b1`, tan stone accent `#9c876f` and pale grey
window frames `#f1f3ef`. The gable monogram is deep cobalt. Roof membrane
is `#585b60` and the lighter ends are `#7c7d7d`. Use M_STONE for solid
surfaces, M_PANE for windows and M_PAVILION for the porter's entrance.

## 6. Ground

Keep the Filtrowa pavement and the alley against Focus open. The high
plinth takes shallow basement lights. Entrance B has steps at the high
ground floor. Follow the base ring for collision and the connector's
mapped spur.

## 7. Night and hours

Night check: no night photo (Filtrowa 1 and institute name searches returned daylight elevations), family default

Family: office tower

Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | porter's entrance at stair B on Filtrowa | warm white | dusk to dawn | kit_lobby |
| stairwells | narrow twin strips at the west gable | soft neutral white | evening, sparse late | kit_stair_strip with office_rows |

By day and in rain: The west gable warms in low sun. The wet approach catches the porter's light and the office rows thin out toward midnight.

## 8. Detail level and budget

L2 triangle budget 1580. The plan counts 1410 triangles including the
roof and ground allowance. Review the Phase 1 top and all orbits first,
then the four-sided day and night facade sheet in Phase 2.

```sh
python3 -I tools/facade_budget.py casement:114 ribbon:1:36 panes:134 stair_strip:2:9 shade:12 canopy:2 --base=290 --budget=1580
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| body | stepped prism | 151 × 12.7 m, 12.6 and 16.4 m high | named Filtrowa outline | M_STONE cream | The lower ends bracket the long central floor |
| connector | flat prism | 2.8 × 8.8 m, 8.1 m high | u=100 m on south wall | M_STONE cream and grey | Short link toward the hall |
| housings | two shallow caps and narrow monitors | largest cap about 17 × 12 m | over the central deck | M_STONE grey membrane | Raised transverse roof bands |
| openings | kit_casements, kit_ribbon, kit_stair_strip | four rows and two gable strips | Filtrowa and west gable | M_PANE and M_STONE | Dense square rhythm and narrow vents |
| entry | kit_lobby and canopy | one raised portal | stair B | M_PAVILION and M_STONE | Night entrance at the porter |
