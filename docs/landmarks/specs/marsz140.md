# Marszałkowska 140: spec

Marszałkowska 140 stands on the east side of Marszałkowska, centred at game x,z about (-1093, -351), with its main face west (-0.94, 0.34). The blue 140 plate at the third portico is visible in `refs/marsz140/s556.jpg`. Site `marsz140` in `game/scripts/landmarks/marsz140.gd` replaces the mapped house and is quiet.

## 1. Identity

1. A 158 m pale limestone base with tall recessed shop glass divided by coloured sign bands.
2. Four shallow projecting porticos, each with three tiers of French windows, paired square columns and iron rails. A tall passage opens under the second, and the third carries the address.
3. White rendered flats with alternating casements and French windows, a long terrace rail and a set-back top.
4. White restaurant parasols at the north, pale escape-room films and a bright yellow pair of bays in the middle, and a dark red rounded awning on the south return.

## 2. Massing

3D check: refs/marsz140/marsz140_top.png 2027-01-01, local top view from the GUGiK LoD2 height grid. The Mapillary obliques show the façade relief and the returns.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| main body | 11594, 6.6–27.4 m | dominant 28 m height band | match: retain the 27.4 m body and its west setback |
| projecting front | 11574, 6.6–20.8 m | street strip around 22 m | match: use the mapped 20.8 m cornice and terrace |
| two-storey base | 11591–11593, 7.6 m | largely covered by the body and the lower street strip | fixed: grade the limestone foot by bay and cut the shop reveals into the street wall |
| four porticos | four projections of roughly 10–11 m | projections on the 20.8 m strip and lower returns on the inner pairs | fixed: open the loggias and give the second portico a 3 m passage recess |
| yard | footprint steps back between its end wings | open strip between no. 140 and the separate courtyard blocks | match: follow the concave back contour and keep the gap |

## 3. Facade

The Mapillary street pictures are from September 2024. The numbered files use the survey's northing in metres. Left is north. The first four tiles of `east.jpg` show the house at s601, s563, s530 and s497.

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| west | Marszałkowska | 270 | refs/marsz140/s620.jpg, refs/marsz140/s598.jpg, refs/marsz140/s576.jpg, refs/marsz140/s556.jpg, refs/marsz140/s534.jpg, refs/marsz140/s512.jpg, refs/marsz140/east.jpg (first row and first tile of row two) | yes | long aligned terraces, three loggia tiers, light stone piers, the glazed bands and the passage |
| south | Świętokrzyska | 180 | refs/marsz140/s512.jpg, refs/marsz140/s470.jpg | yes | end wall, ground-floor openings and dark red rounded canopy |
| north | north return | 0 | none (trees and street furniture hide most of the return and its door arrangement) | no | carry the base and window rhythm around the corner |
| east | yard | 90 | none (the yard-facing walls have no direct view in the supplied set) | no | simple window rows along the mapped back contour |

The three runs between porticos carry 10, 13 and 9 residential axes north to south. Each portico uses a three-axis `kit_rhythm` with equal weights. Alternate 2.3 m and 1.2 m base openings on the connecting runs. At the two middle porticos, the photos show a large clear centre and smaller upper squares to the sides.

## 4. Roof

Flat grey roof at 27.4 m. The lower terrace at 20.8 m follows the projecting street edge with a low iron rail. The 3D height grid resolves the setback and the wing widths.

## 5. Colour and material

| part | colour | material code |
| --- | --- | --- |
| limestone base | #ddd8c9 | M_STONE |
| granite foot | #a3a09a | M_STONE |
| upper render | #e9e6da | M_STONE |
| iron rails and dark frames | #3b3d3a | M_STONE |
| roof | #6b6e6d | M_STONE |
| yellow shop fascia | #f2d21f | M_STONE |

## 6. Ground

Sample the pavement half a metre out from each opening. The granite foot follows the slope, windows rise by 0.6 m, and doors meet the sill at pavement height. The second portico has a 4 m wide, two-storey recess with a soffit and a dark back wall. The footprint remains closed to the car.

The shop signs read OBIAD U RADCY, SUKNIE WIECZOROWE, UCIECZKA Z POKOJU, ODZIEŻ NA WAGĘ, LAS RZECZY, KAWA NA TRZY, APTEKA POD KROPLĄ, PÓŁKA PRZY BRAMIE and TĘCZA PODRÓŻE. The third portico has a house door and a blue 140 plate. Three parasols and the south canopy are the only ground-floor projections beyond 0.5 m.

## 7. Night and hours

Night check: no night photo (the September 2024 collection shows daytime and lit shopfronts in lower light at s598 and s534).

Family: residential grid, neon and letters

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | shop glazing | golden restaurant, violet escape room, warm yellow shop, amber LAS RZECZY, warm-white coffee and cool pharmacy glass | dusk to dawn | M_PAVILION shop glass |
| edges | pharmacy and passage | green cross and a short warm soffit strip | dusk to dawn | M_LAMP quads |

The residential windows and the setback panes use the shared flats_warm schedule.

By day and in rain: the yellow fascia reads between the limestone piers by day. Warm amber glass, the deep passage and the pharmacy cross give separate accents in rain. The dress shop, the red shop and the travel agency are shut after dark.

## 8. Detail level and budget

L2. Budget exception for the 158 m opening view: 9000 triangles in the shared city mesh. The street base, passage and loggias carry the depth. The courtyard and upper windows use flat panes.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| shop bays | cut stone opening with returned jambs | 2.3 m and 1.2 m wide, 0.25 m deep | west front and end walls | M_STONE and M_PAVILION | two sheets of glass divided by a coloured fascia or film |
| porticos | shallow loggias and paired posts | four fronts, roughly 10–11 m wide | west projections | M_STONE and M_PANE | French windows and iron rails |
| passage | jambs, soffit and landing | 4 m wide, 3 m deep | second portico | M_STONE and M_LAMP | warm strip against a dark recess |
| terrace | flat deck and iron rail | cornice at 20.8 m | western edge of the upper setback | M_STONE | long stepped silhouette |
| escape-room film | white panes with dark line art | four upper bays | middle of the west front | M_STONE | original graphic motifs |
| parasols and awning | low-poly canvas | within 3 m of the street wall | first portico and south return | M_STONE | white restaurant umbrellas and a rounded red canopy |
