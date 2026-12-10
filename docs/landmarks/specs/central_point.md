# Central Point

## 1. Identity

At the Świętokrzyska–Marszałkowska intersection, Central Point rises from a
recessed stone lobby, a glossy lower belt and a tall charcoal grille. The
glazed shaft has silver vertical edges and two terraces on the Zielna side.
Igrek, also requested in Row 205, stands on Emilii Plater and has a separate
site and spec.
[Immobel project and completed-building photographs](https://www.immobelgroup.com/en/projects/central-point)

## 2. Massing

3D check: refs/central_point/3dtiles/central_point_top.png 2026-12-01

Survey `python3 -I tools/massing_parts.py -1149,-184,-1099,-132 --heights`.
The live Tiles model shows parking and metro covers at this exact location.
It predates the 2021 tower. The final footprint comes from the current map
and the elevations from the developer's completed-building photographs
and Mapillary. A full-height photo across Marszałkowska shows the upper
screen flush with the shaft and the podium taking about the bottom fifth
of the exterior. The deck and terrace depths are provisional pending a
contemporary overhead view.
[Full-height Mapillary view, 2026-09-16](https://www.mapillary.com/app/?pKey=1394248545584174)
[Immobel completion release](https://www.immobelgroup.com/en/news/central-point-with-occupancy-permit)

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Main shaft at −1122, −152 | 14 corners, 33 × 32 m, 1049 m², h 73.6 m, min h 9.9 m | Tiles still show parking. Current photos show blue-grey curtain glass and pale verticals over the grille | differs: use a continuous shaft to 81.4 m from the 22-level section and the 86 m architectural top |
| North shoulder at −1130, −174 | 6 corners, 27 × 4 m, h 24.1 m | Parking in Tiles. The completed Zielna side has a narrow higher podium shoulder and a setback terrace | differs: use the current map shoulder up to 26.5 m |
| Lower wrap at −1125, −156 | 16 corners, 37 × 37 m, h 14.2 m above the 3.3 m base | The completed south and east elevations show a blue glazed belt below a charcoal grille | differs: carry the main podium to 18.5 m and retain the east overhang |
| Recessed ground at −1122, −162 | 19 corners, 30 × 35 m, h 4.3 m | Recent street photos show recessed ground glazing and thick stone piers under the projecting belt | differs: retain the setbacks in the current map and give the podium a 4.35 m ground floor |
| Overhang at −1124, −138 | h 5.3 m, 2 m² | Recent street photo shows the south canopy line | differs: represent it with the shared soffit |
| Overhang at −1130, −136 | h 5.3 m, 2 m² | Same south canopy | differs: represent it with the shared soffit |
| Overhang at −1135, −135 | h 5.3 m, 3 m² | Same south canopy | differs: represent it with the shared soffit |
| Pier at −1104, −149 | h 4.3 m, 1 m² | Corner stone pier at the east overhang | differs: retain a plain structural pier |
| Pier at −1106, −146 | h 4.3 m, 1 m² | Stone pier around the corner | differs: retain a plain structural pier |
| Pier at −1111, −144 | h 4.3 m, 1 m² | South arcade stone pier | differs: retain a plain structural pier |
| Pier at −1117, −142 | h 4.3 m, 1 m² | South arcade stone pier | differs: retain a plain structural pier |
| Pier at −1124, −138 | h 4.3 m, 1 m² | Pier below the south overhang | differs: retain a plain structural pier |
| Pier at −1130, −136 | h 4.3 m, 1 m² | Pier below the south overhang | differs: retain a plain structural pier |
| Pier at −1134, −134 | h 4.3 m, 1 m² | Pier at the west end of the south arcade | differs: retain a plain structural pier |
| Pier at −1137, −141 | h 4.3 m, 1 m² | Recessed pier at the west turn | differs: retain a plain structural pier |
| Terrace decks | Lower wrap and shoulder are mapped as separate parts | Absent from Tiles. The developer identifies terraces at levels four and seven | differs: use green decks at the two lower steps |
| Crown and roof deck | No separate roof outline | Absent from Tiles. A dark flush screen tops the completed shaft in the east street photo | differs: continue the exterior face to 86 m around the flat 81.4 m deck |
| Metro entrances and the PAST-a complex | Outside the enclosure | Stand apart on the pavement and beyond Zielna | not ours: existing metro and PAST-a models stay with the city |

## 3. Facade

On Marszałkowska the main podium openings read `[2, 1, 1, 2, 1, 1, 2]`.
The Świętokrzyska return is `[1, 1, 1, 1, 2, 1, 1]`. Use dark grouped
`kit_curtain` fields over pale base piers. The Zielna return includes the
parking ramp and lobby, `[-2, 1, 1, 2, 1, 1]`. The upper glass changes
plane at the pale edge fins. Use grouped curtain modules at the crown
and podium, and a tower skin on the shaft in the facade pass.

## 4. Roof

The 86 m architectural top is a flat screened crown. Represent the
main deck at 81.4 m with a charcoal roof and the screen flush with the
shaft to 86 m. The fourth- and seventh-level terraces are lower and
green. The precise arrangement of equipment is open until a newer
view replaces the parking-lot Tiles capture.

## 5. Colour and material

Wall curtain tint `#536f83`, accent charcoal grille `#333d46`,
frames and edge fins silver `#c4cbcc`. Ground piers are warm grey
stone `#98958b` and the roof is charcoal `#48535e`. Use M_STONE for
the structural volumes, and M_SKIN, M_PAVILION and M_LAMP in the
facade pass.

## 6. Ground

The bases of the stone piers follow the recessed storefront and lobby.
The building overhangs the sidewalk inside its outer perimeter. Leave
the corner crossing, independent metro shelters and Zielna ramp clear.
Retail graphics use fictional lettering.

## 7. Night and hours

Night check: refs/central_point/night/central_point_night_1.jpg 2022-08-04

Family: office tower, edge and crown

Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | recessed glass at the intersection | warm neutral cream | dusk to dawn | kit_lobby |
| edges | underside of the glazed belt at the corner | warm white, spaced downlights | dusk to dawn | M_LAMP strips |
| aviation | roof corners at the architectural top | steady red | dusk to dawn | kit_aviation |

By day and in rain: The blue corner mirrors the afternoon sky and the silver edges pick up the light. The rain-dark paving catches the warm downlights beneath the belt. The office rows thin out through the evening.

## 8. Detail level and budget

L2 triangle budget 2500. The plan estimates 2262 with an allowance for the
massing and crown. Review the setbacks on the turntable and the ground
corner at the driving zoom in the second phase.

```sh
python3 -I tools/facade_budget.py curtain:4:140 curtain:4:44 shopfront:18 lesenes:4:12 canopy:2 shade:20 --base=430 --budget=2500
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| ground | recessed plan and piers | 4.35 m floor | below the podium | M_STONE grey quartz | Raised corner |
| podium | two stepped prisms and north shoulder | 4.35–26.5 m | street and Zielna terraces | M_STONE blue and charcoal | Blue belt and grille |
| shaft | rectilinear prism | 33 × 32 m plan, 81.4 m deck | above podium | M_STONE phase 1 and M_SKIN phase 2 | Tall blue-grey shaft |
| crown | flush screen around flat deck | 86 m architectural top | on main deck | M_STONE charcoal | Screen around services |
| entry | kit_lobby and lamps | three main glazed fields | recessed corner | M_PAVILION and M_LAMP | Warm retail and lobby |
