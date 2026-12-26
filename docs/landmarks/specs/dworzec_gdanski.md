# Dworzec Warszawa Gdańska · [Zygmunta Słomińskiego 6](https://koleo.pl/dworzec-pkp/warszawa-gdanska) · (−2009, −2713) · north side facing SSE · roof sign in refs/dworzec_gdanski/street/map_1050992458637892.jpg

## 1. Identity

A pale bar with a high ribbon of windows stands over a recessed stone foot.
Its rounded corners and the two shop fronts curling into the passage are the
street landmarks. From above, look for a broad dark hall turning towards
the railway between two lower white wings, a square notch on the west and
a glazed stair beside a concrete lift. Five long glass wedges mark the M1
interchange. Only the raised letters WARSZAWA GDAŃSKA appear on the building.

## 2. Massing

3D check: build/gdanska/lod2_top.png 2026-12-26 (GUGiK height plan), with refs/dworzec_gdanski/3dtiles/dworzec_gdanski_h000.png and refs/dworzec_gdanski/3dtiles/dworzec_gdanski_h045.png

The available Tiles orbits look north and northeast. The Tiles top was
unavailable. Reproduce the measured top in the line above with
`python3 -I tools/massing_parts.py -2055,-2741,-1960,-2670 --heights=build/gdanska/lod2_top.png`.
The map positions below are vertex means. The long street edge starts
at (−2023.1, −2683.1) and runs along (0.932, −0.362). Height zero is
the mouth of the passage. The service yard lies slightly lower.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Forecourt bar at −2010, −2695 | h 7.6 m, 45 × 10 m, laser roof about 9 m | h000 shows a shallow continuous upper lip with a taller glazed group at the east end | fixed to a 3.58 m soffit, 8.48 m felt deck and 8.60 m rim. Round both outside corners and pull the lip back 0.82 m over the mouth |
| Hall at −2008, −2718 | h 7.6 m, 26 × 35 m, laser relief varies | h045 shows the swept sides, broad dark roof, transverse seams and a short west return against the stair | fixed with seven cross sections rising from 8.04 to 9.20 m and falling to 8.85 m at the tracks, plus a separate 8.81 m return |
| East wing at −1991, −2720 | h 4.3 m, 11 × 25 m, laser roof about 5 m | h000 shows a narrow curved deck with a step near the tracks | match the mapped recesses with a 4.80 m edge |
| West wing at −2019, −2715 | h 4.3 m, 29 × 21 m, laser roof about 5 m | h045 shows two arms, a court open to the sky and a short red porch | fixed to 4.80 m with the actual court and a separate loading canopy |
| Rear stair at −2028, −2726 | h 4.3 m, 14 × 6 m, tagged retail | h045 shows a glazed slope and a separate pale shaft on the yard side | fixed to a 14.6 × 4.08 m stair, roof 2.25 to 4.45 m, and 3.82 × 2.95 m lift rising to 6.10 m |
| North stub at −2001, −2732 | h 4.3 m, 3 × 2 m | hidden by hall in both orbits | match its own ring, 4.20 m plus rim, guess |
| Forecourt metro canopy | entrance 12, separate stair traces outside the named outline | h000 and h045 show the high mouth at the east end and a low western toe | fixed with one 11 × 4.8 m wedge tucked beside the west lip. The prop and its wall share one centre and yaw |
| East entry porch | absent from roof tags | h000 shows a short projection below the taller panes | fixed with a 6.8 m dark canopy |
| Roof plant | no separate building tags | h045 shows scattered light hoods in two broken rows, fewer on the hall | fixed with roof boxes, fans, thin flues and a west aerial |
| Rail hut at −1979, −2729 | h 4.3 m, 10 × 7 m | red walls, dark roof | not ours, detached rail service building |
| Rail hut at −1967, −2727 | h 4.3 m, 10 × 7 m | second red block by the viaduct | not ours, detached rail service building |
| Forecourt box at −2037, −2680 | h 4.3 m, 3 × 2 m | small freestanding volume west of the glass | not ours, separate access infrastructure |
| Forecourt box at −2039, −2673 | h 4.3 m, 3 × 3 m, round plan | round freestanding structure on the plaza | not ours, separate forecourt infrastructure |
| Forecourt box at −2051, −2676 | h 4.3 m, 3 × 3 m | beyond the west access | not ours, separate mapped vent |
| Tracks, platforms and viaduct | independent rail and bridge data | north of hall and east beyond both huts | not ours, city rail and road meshes |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| Bar south | Słomińskiego | 0 | refs/dworzec_gdanski/street/map_1050992458637892.jpg and refs/dworzec_gdanski/street/map_2978277372390543.jpg | yes | Pale end panels, narrow upright panes, high transom, roof name towards the east |
| Passage | forecourt | 45 | refs/dworzec_gdanski/street/map_2155887318271657.jpg and refs/dworzec_gdanski/street/map_1170419788345860.jpg | yes | Curving reveals, warm irregular stone, brown boards, square grey supports, full-height dark glass in pale joinery, twin lamp heads and two different poster drums |
| Bar west | taxi yard | 270 | refs/dworzec_gdanski/street/map_1951715252056948.jpg | yes | One five-light high slot, largely blank concrete, sandstone and a narrow door beneath |
| Bar back and west wing | service road | 315 | refs/dworzec_gdanski/street/map_1852617205379994.jpg and refs/dworzec_gdanski/street/map_1510761893565355.jpg | yes | Short back return, white service wall, three pairs of barred openings, red foot, flues and aerial |
| West wing north | loading yard | 225 | refs/dworzec_gdanski/street/map_1377069660708382.jpg | no | Two service doors, small square windows around the court and shallow canopy |
| Northwest stair and lift | west approach | 270 | refs/dworzec_gdanski/street/map_1377069660708382.jpg and refs/dworzec_gdanski/street/map_1510761893565355.jpg | yes | Tall glazed end, concrete return with lift door, glazed stair beneath sloping steel fascia |
| Hall west | courtyard | 270 | refs/dworzec_gdanski/street/map_1377069660708382.jpg | no | Pale clerestory divisions above low roof, bay spacing supplemented by h045 |
| East end and wing | viaduct | 90 | none (refs/dworzec_gdanski/street/map_1088668871619105.jpg shows the green viaduct but hides the wall) | no | Guess the west slot, paired grilles and red plinth around the measured steps |
| Hall north | railway | 180 | none (track face hidden in street pack) | no | Guess the carried glazing rhythm, with tall vertical panes and 16 divisions from the earlier survey |
| Metro | street and median | 0 | refs/dworzec_gdanski/street/map_167152992051209.jpg and refs/dworzec_gdanski/street/map_158242142975710.jpg and refs/dworzec_gdanski/street/map_1354798373330821.jpg | yes | Glazed head above an open entrance, fine steel hoops, one constant pitch to a low closed end |

From west to east the upper ribbon has 15 panes, 15 around the shallow
return and 11 taller east panes. This subdivision is an estimate where
the street furniture masks the transoms. The street displays use
`kit_rhythm` groups [2,2,1,2,2] and [2,1,2,2]. The service wall reads
[-3.2,1,1,-0.45,1,1,-0.45,1,1] from the yard to the bar. Grilles have
vertical bars and three rails. Continue them on the blind-side guess.

## 4. Roof

Dark felt on the broad bar and hall, cooler narrow coping, transverse
laps across the curving hall and a pale standalone lift cap. Leave the
notch between the bar and west arm open. The sign rises on six braced
supports behind the street parapet. Both access roofs carry real ribs.

## 5. Colour and material

Concrete #d0cec8, warm cut slabs from #e4d5c3 to #ad806b, charcoal
frames #414b52. The wings use white render, a half-metre red brick
base and aluminium surrounds. The hall roof uses #535961. The rear
glass roof takes the shared sky response. StreetProps uses cool panes
with open sightlines around the yellow strips in the opaque actor material.

## 6. Ground

Give the occupied shop halves, columns, service arms, hall, lift, stair
and poster drums separate collision. Leave the passage free as far as
the lobby. The grey and dark green poster drums replace the two mapped
props at their own points. The art is a zigzag and gold stripe. The
building owns the rear access at ref 11 and collision for ref 12.
StreetProps draws ref 12 and refs 1–4, with the mouth facing local −z.
No new paving, lamps on the roadway, platforms or underground rooms.

## 7. Night and hours

Night check: refs/dworzec_gdanski/street/map_1130112047457218.jpg 2026-12-26

Family: screens and shop glass, neon and letters

Profile: public_dark

The 2018 street shot resolves bright stair lights through the glass.
It does not resolve the hall or name. Their hours and colours are game
defaults. Keep the upper ribbon dark and use the existing dusk response
for the entrance, sign and lamps.

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| stairwells | five metro wedges | yellow beneath the pitch | dusk to dawn | _xbeam with LIT_SIGN in the merged prop |
| stairwells | track stair, shaft and door | cool glass and pale warm strips | dusk to dawn | kit_curtain_grid and kit_crown_band |
| lobby | hall at the back of the passage | warm neutral | dusk to dawn | kit_lobby and kit_crown_band |
| lobby | shops along the curved walls | lit lower panes with dark transoms | evening and the display schedule | kit_display_window |
| lobby | track curtain | four warm lower bays | dusk to dawn | kit_curtain_grid |
| edges | soffit and twin lamp | cream | dusk to dawn | _beam and _soffit in M_LAMP |
| letters | street roof rack | cream | dusk to dawn | kit_letters in M_LAMP |

By day and in rain: Low sun picks out the sandstone, concrete lip and steel ribs. Wet paving catches the entrance light. The letters and yellow strips stay brighter than the glass.

## 8. Detail level and budget

L3 triangle budget 6234. The station measures 5195 triangles plus a
20 percent allowance. Each of the five StreetProps wedges measures 246
triangles against 250. The two owners use their existing merged surfaces.

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| Bar | curved prism, kit_curtain_grid and kit_ribbon | 45 × 10 m | street | M_STONE and pavilion glazing | floating ribbon with narrow end slots |
| Passage | two curved prisms, kit_flagstones and kit_display_window | 7.6 m throat | under bar | sandstone, oak, aluminium | flared shop walls |
| Hall | swept sections and raised fins | 26 × 35 m | rear | felt and glass | cambered roof |
| Wings | mapped prisms, kit_casements and kit_railing | 4.8 m | east and west | white over red | stepped service courts |
| Access | glazed pitch and lift, kit_curtain_grid | 14.6 m run | northwest | steel and M_GLASS_ROOF | sloping stair and glazed lift |
| Wedges | single glazed incline | 11 × 4.8 m, 4.5 to 1 m | forecourt, median and south footway | StreetProps | open head and yellow strips |
| Sign | kit_letters | 1.23 m body | east half of street roof | M_LAMP | place name only |
| Drums | round prisms and stepped dome | 3.57 and 4.2 m | forecourt | grey and green | invented geometric art |
