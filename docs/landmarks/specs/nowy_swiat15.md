# Nowy Świat 15/17

Site `nowy_swiat15` in `landmarks/srodmiescie.gd`. The April and June 2026 street photos
show the rebuilding inscription at the corner. The city's [address notice](https://warszawa19115.pl/-/muzeum-odbudowy-warszawy)
identifies the same building as Nowy Świat 15/17. The plates are too soft to read with confidence.

## 1. Identity

Cream stone above a much darker glazed base. Tall transomed rectangles with a smaller window
over each, a deep cornice wrapping the corner and two low green copper roofs. On Aleje, the
broad stair and the recessed passage by the west connector give the front its setting.

## 2. Massing

3D check: refs/ns1517/3dtiles/ns1517_top.png 2026-12-13

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Nowy Świat 15/17 mapped parcel | 601 m² retail, 10.9 m tag, 20 corners, LoD2 roof bands 15–16 m | Two three-tier volumes meet at the break in the street frontage, with a low connector to the west | fixed: split the outline and use the photo and roof heights |
| Corner house | South and east of the courtyard notch in the same map ring | Seven bays along Aleje across 24.5 m, four along the 14.5 m Nowy Świat face. Court side 16.3 m deep. Eave about 12.5 m, ridge about 15.5 m | fixed: deep overhang and broad shallow hip |
| North wing | Part of the same outline between the 14.5 m return and the north party wall | Four-bay street face with lower wall head, 11.4 m eave and roughly 14.4 m ridge. In plan it runs north 12.5 m from the street jog | fixed: add the lower seamed wing roof and valley |
| West connector | 7.5 × 6.5 m tail of the OSM outline, outside the house's LoD2 roof | Low panel-fronted connector above the alley, flat plant deck and a shallow hood facing Aleje | fixed: give the connector a raised floor and keep the alley open |
| Brown Aleje block | `blk_28126427`, 784 m², 17.5 m tag and its own taller LoD2 roof | Brown west block beyond the low connector with its own long higher range | not ours: adjacent parcel |
| Pałac Kossakowskich | 648 m² named ring, its own LoD2 roof | Pale silver roof directly against the north wing, taller projecting end pavilion | not ours: northern neighbour |
| Across Nowy Świat | 165 m² corner part at (−247, 188), 7.6 m tag | Separate low block across the street | not ours: east of Nowy Świat |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| south | Al. Jerozolimskie | 0 | refs/ns1517/streetview/E1fPFTuF8jwf5Ua_tWVi2w_h334.jpg | yes | Seven stone bays, tall transomed windows and smaller square upper windows, tablets and rosettes, slender rail, seven glazed base bays and three wide risers |
| east | Nowy Świat | 90 | refs/ns1517/street/map_1529840902118229.jpg, refs/ns1517/street/map_1723862858859712.jpg | yes | Four tall and four short windows above four shop panes, then a lower four-bay wing with a twin-window balcony, a central entrance and two display panes |
| west | Passage from Aleje | 270 | refs/ns1517/streetview/IQjFMZidtDF_qifG1Lc8Iw_h019.jpg | no | Narrow passage at the brown block and the flank of the deep Aleje cornice. The orbit shows one tall courtyard opening behind |
| north | Party wall and court | 180 | none (party wall against the palace; court geometry only from the orbit) | no | Concealed join with the palace and the plain inner shoulders seen in the north orbit |

South `kit_rhythm` `[1, 1, 1, 1, 1, 1, 1]`. East corner and lower wing each `[1, 1, 1, 1]`.
Corner windows start at about 5.1 m, 3.5 m tall, with shallow upper lights at 10.15 m. Dark
bronze frames, cross bars to the tall panes and mullions above. Stone panel between each pair.
Dark raked wire follows the narrow ledge on both faces. The wing has a centred iron balcony over
the door, lighter cream-brown coursed stone below and a shallow cornice. Court has the single
large opening on the house visible in the orbit. Street photos of the enclosed returns are absent.

## 4. Roof

`refs/ns1517/3dtiles/ns1517_top.png` and `ns1517_h225.png` show a wide, shallow hipped roof on
the high house, with its long ridge parallel to Aleje, and a lower hip running back toward the
palace. Five flat raised rooflights, four on the lower wing and one facing the court on the main
roof. One small hood breaks the lower street pitch. Capped vents and the taller cluster by the
court break the quieter north and west pitches. The shallow shoulders and deep projecting tops
provide snow-catching geometry. Raised standing seams and the darker valley separate the copper pans.

## 5. Colour and material

Warm limestone `#ded2b9`, contrasting darker grey-brown base `#8e8172`, deep bronze
frames `#383532`, sage copper `#7e9176` with dark raised seams. North wing stone is a quieter
rose buff. The steps are pale grey granite. All share the city's building material.

## 6. Ground

Three shallow risers across most of Aleje reach the raised shop sill. The lower wing on Nowy
Świat meets the sidewalk and has a separate central doorway. Open passage under the low
connector. Collide the full house perimeter, the stepped front and the connector above headroom.

## 7. Night and hours

Night check: refs/nowy_swiat15/night/nowy_swiat15_night_1.jpg 2019-02-20. Bright shop windows and scattered warm upper windows, no facade lights. night_2 (2026-07-07, the house empty) shows the base nearly dark. The game keeps a few honey panes.

The local blue-hour Mapillary view `refs/ns1517/street/map_1015583121014786.jpg` shows a few
interior lights and dark upper windows. The display colour follows curator J.

Family: screens and shop glass

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | Selected ground-floor panes on Aleje and Nowy Świat, separated by dark stone piers | honey #FFD088, shared warm display tone | dusk to dawn, selected bays stay on | `kit_display_window` M_PAVILION warm preset |

By day and in rain: dusk warms the Aleje stone and puts a sky tint on the windows around the
corner. In rain the honey panes leave separate warm patches beneath the pier line.

The unlit fascia reads WARSZAWA PO ODBUDOWIE (“Warsaw rebuilt”). Upper windows are mostly dark. Per-shop cutoffs require a timed pavilion mode. The roof,
fascia inscription and connector have no dedicated lights.

## 8. Detail level and budget

L3, 2,500 triangles. Shared building surface. Facade budget estimate 2,196 triangles
(30 casements, 3 balcony runs, 14 shop bays, 10 shade bands, 4 courtyard panes, 8 stacks,
plus 1,540 for the volume, seams, steps, shop transoms and open rail details).
Turntable top and both public faces first, then driving closeups by day, dusk, night, dead
of night and rain, then reel stills.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| corner | polygon with hipped roof | 24.5 × 16.3 × 15.5 m | Aleje corner | limestone, copper | deep cornice and wide hip |
| wing | offset prism with lower hipped roof | 15 × 12.5 × 14.4 m | Nowy Świat behind the corner | rose buff, copper | second cornice and valley |
| connector | suspended deck with soffit | 7.5 × 6.5 m, 3.4 m clearance | west alley | dark stone | gap to the brown block |
| windows | kit_casements | 30 tall and short | upper rows of both fronts | bronze frames, dark blue glass | vertical paired rhythm |
| rail | kit_balcony_run RAKED_WIRE and IRON | corner ledge and paired wing bay | at upper window sill | bronze iron | open silhouette against glass |
| base | kit_display_window, kit_ledge and stone piers | 14 ground openings | Aleje and Nowy Świat | grey-brown stone, honey glass | shop display light |
| roof openings | slope-mounted glass, kit_dormer and kit_chimney | five lights, one hood and small vents | both hips | patinated grey-green | roof texture and silhouette |
| steps | three granite risers | about 24 m wide | Aleje | grey granite | shallow street approach |
