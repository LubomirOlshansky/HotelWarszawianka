# Marszałkowska 140: spec

Marszałkowska 140 stands on the east side of Marszałkowska, centred at game x,z about (-1093, -351), with its main face west (-0.94, 0.34). The blue 140 plate at the third portico is visible in `refs/marsz140/s556.jpg`. Site `marsz140` in `game/scripts/landmarks/marsz140.gd` replaces the mapped house and is quiet.

## 1. Identity

1. A 158 m sandstone base with a dark granite foot, visible mortar courses and tall recessed shop windows with coloured sign bands.
2. Four shallow projecting porticos, each with three tiers of French windows, paired 0.90 m columns and iron rails. A tall passage opens under the second, and the third carries the address.
3. White rendered flats with alternating casements and French windows, a long terrace rail and a set-back top.
4. White restaurant parasols at the north, pale escape-room films and a bright yellow pair of bays in the middle, and a dark red rounded awning on the south return. The west shops have three cloth awnings and four projecting signs facing along the street.

## 2. Massing

3D check: refs/marsz140/3dtiles/marsz140_h090.png 2027-01-01, with marsz140_h270.png from the yard: one long flat-roofed body, its top storey set back behind a terrace, four porticos on the street. A top view from the GUGiK LoD2 height grid (marsz140_top.png) gave the levels, and the Mapillary obliques show the façade relief and the returns.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| main body | 11594, 6.6–27.4 m | dominant 28 m height band | match: retain the 27.4 m body and its west setback |
| projecting front | 11574, 6.6–20.8 m | street strip around 22 m | match: use the mapped 20.8 m cornice and terrace |
| two-storey base | 11591–11593, 7.6 m | largely covered by the body and the lower street strip | fixed: grade the granite foot by bay and cut the shop reveals into the sandstone wall |
| four porticos | four projections of roughly 10–11 m | projections on the 20.8 m strip and lower returns on the inner pairs | fixed: open the loggias and give the second portico a 3 m passage recess |
| yard | footprint steps back between its end wings | open strip between no. 140 and the separate courtyard blocks | match: follow the concave back contour and keep the gap |

## 3. Facade

The Mapillary street pictures are from September 2024. The numbered files use the survey's northing in metres. Left is north. The first four tiles of `east.jpg` show the house at s601, s563, s530 and s497.

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| west | Marszałkowska | 270 | refs/marsz140/s620.jpg, refs/marsz140/s598.jpg, refs/marsz140/s576.jpg, refs/marsz140/s556.jpg, refs/marsz140/s534.jpg, refs/marsz140/s512.jpg, refs/marsz140/east.jpg (first row and first tile of row two) | yes | long aligned terraces, three loggia tiers, light stone piers, the glazed bands and the passage |
| south | Świętokrzyska | 180 | refs/marsz140/s512.jpg, refs/marsz140/s470.jpg | yes | end wall, ground-floor openings and dark red rounded canopy |
| north | north return | 0 | none (trees and street furniture hide most of the return and its door arrangement) | no | carry the base and window rhythm around the corner |
| east | yard | 90 | none (the yard-facing walls have no direct view in the supplied set) | no | simple window rows along the mapped back contour, including the former photo fronts' flat ground-floor rhythms of 4 and 6 bays on the north returns and 4 bays on each east run |

The three runs between porticos carry 10, 13 and 9 residential axes north to south. Each portico uses a three-axis `kit_rhythm` with equal weights. Alternate 2.3 m and 1.2 m base openings on the connecting runs. At the two middle porticos, the photos show a large clear centre and smaller upper squares to the sides.

Round 2 uses the yellow, green and red window dressing in s556 and s576 as the cue for two-colour panels on the lower panes. Eight shops use a wide recessed case with a floor, trade-specific goods and a warm back wall. The existing portico columns widen from 0.38 m to 0.90 m, based on the proportions in s556 and s620.

## 4. Roof

Flat grey roof at 27.4 m. The lower terrace at 20.8 m follows the projecting street edge with a low iron rail. The 3D height grid resolves the setback and the wing widths.

## 5. Colour and material

| part | colour | material code |
| --- | --- | --- |
| sandstone base | #cdbf9f | M_STONE |
| granite foot | #77736c | M_STONE |
| upper render | #e9e6da | M_STONE |
| upper balcony and terrace trim | #ddd8c9 | M_STONE |
| iron rails and dark frames | #3b3d3a | M_STONE |
| roof | #6b6e6d | M_STONE |
| yellow shop fascia | #f2d21f | M_STONE |

## 6. Ground

Sample the pavement half a metre out from each opening. The granite foot follows the slope, windows rise by 0.6 m, and doors meet the sill at pavement height. The second portico has a 4 m wide, two-storey recess with a soffit and a dark back wall. The footprint remains closed to the car.

The ground-floor fascias span each shop's bays, with 1.0 m panels and 0.60 m capital letters. The shop signs read OBIAD U RADCY, BANK NA STYK, BOCHEN Z ROGU, SUKNIE WIECZOROWE, UCIECZKA Z POKOJU, ODZIEŻ NA WAGĘ, LAS RZECZY, KAWA NA TRZY, APTEKA POD KROPLĄ, PÓŁKA PRZY BRAMIE and TĘCZA PODRÓŻE. The third portico has a house door and a blue 140 plate.

Trees and the stop mask the tenants in the north-run openings in s598 and s620. The two new shops use the bank and bakery fallback. BANK NA STYK is “Bank on a Shoestring,” a nod to a budget stretched by Warsaw housing prices. BOCHEN Z ROGU is “Loaf Around the Corner.” The board words CHLEB, CIUCH, LEKI and LOTY mean bread, clothes, medicine and flights.

The bakery has a red awning, the second-hand shop has ochre, and the café has teal. Their hems sit 2.6 m above the pavement at the 1.1 m projection. Four 0.90 m square hanging signs carry an emblem and a short word. Both faces are lettered, including the north face seen by southbound drivers.
The three fascias above cloth keep at least 0.16 m between the board and the top of the awning.

## 7. Night and hours

Night check: no night photo (the September 2024 collection shows daytime and lit shopfronts in lower light at s598 and s534).

Family: residential grid, neon and letters

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | shop glazing and case backs | golden restaurant, violet escape room, warm white and amber shop panes and case backs | dusk to dawn | M_PAVILION shop glass |
| edges | pharmacy and passage | green cross and a short warm soffit strip | dusk to dawn | M_LAMP quads |

The residential windows and the setback panes use the shared flats_warm schedule.

By day the yellow fascia and painted panels break up the sandstone piers. In rain the warm display cases, the passage and the pharmacy cross provide separate accents.

By day and in rain: the west sun lights the pale front in the afternoon; the awnings and lit cases mirror in the wet pavement.

## 8. Detail level and budget

L2, triangle budget 11,399, an exception for a 158 m front on the game's first street. The site measures 10,981 triangles on the flat-ground mesh probe, including 18 painted yard openings. The existing two city-mesh tiles and building material carry the frontage. All new details sit below 10 m. The portico refit resizes the existing posts.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| shop bays | cut stone opening with returned jambs | 2.3 m and 1.2 m wide, 0.25 m deep | west front and end walls | M_STONE and M_PAVILION | two panes divided by a coloured transom |
| display cases | recessed floor, trade goods and warm back | 0.45 m case depth behind each opening | one wide pane at eight shops | M_STONE, M_LAMP and M_PAVILION | open-fronted ground kit case |
| signs and posters | fascia, built letters, enamel blades and flat coloured panels | 1.0 m fascia, 0.90 m blades | west frontage | M_STONE | shop identity from the lane |
| porticos | shallow loggias and paired posts | four fronts, roughly 10–11 m wide, 0.90 m posts | west projections | M_STONE and M_PANE | French windows and iron rails |
| passage | jambs, soffit and landing | 4 m wide, 3 m deep | second portico | M_STONE and M_LAMP | warm strip against a dark recess |
| terrace | flat deck and iron rail | cornice at 20.8 m | western edge of the upper setback | M_STONE | long stepped silhouette |
| escape-room film | white panes with dark line art | four upper bays | middle of the west front | M_STONE | original graphic motifs |
| parasols and awnings | low-poly canvas | 1.1 m projection for the three west awnings | first portico, three west shops and south return | M_STONE | white umbrellas, coloured awnings and rounded red canopy |
