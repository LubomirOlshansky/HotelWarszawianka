# Moliera 2–6

## 1. Identity

Moliera 2 and 6, east of Moliera Street around (-827, -1114) and (-802, -1051). The arcade faces the opera to the south-west; the end faces south-south-east toward Trębacka. Site key `moliera2` in `game/scripts/landmarks/moliera.gd`.

The three yard houses behind the arcade, at (-794, -1099), (-812, -1107) and (-796, -1130), are the site `moliera_yard` in the same script (cream plaster, beige firewall, orange tile, a grey felt deck on the low block; profile flats_warm). No street sees them, so there is no street-level photo and no spec of their own.

## 2. Massing

3D check: checked against the 3D view by the lane session 2026-12-26, orbit of 8 headings and top (`moliera_top.png`, `moliera_h000.png` to `moliera_h315.png`).

Map roof heights are LoD2 bands above the lowest sampled ground per footprint. The 3D view column records the lane session's description.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| north slab | 70 × 13 m, 17.7 and 18.4 m roof bands | Two main window rows above the arcade, flat deck and north junction | fixed: recessed ground floor and flat upper mass |
| Trębacka half | 56 × 21 m, 17.1 and 19.2 m roof bands | Flat deck, five end bays and rear kick | fixed: end geometry and plant deck |
| yard houses: long range | 47 × 8 m, 14.1, 16.4 and 18.5 m bands | 45 m house and higher southern bays | fixed: stepped gables and raised west wall |
| yard houses: low western block | 17 × 18 m, 14.8 m roof band | Low white outbuilding with a grey flat roof | differs: lower volume follows the lane description |
| yard houses: northern attachment | 25 × 16 m, 8.7, 13.5 and 16.1 m bands | Rear adjoining yard mass | fixed: lower pitched volume |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| opera front | Moliera | 315 | refs/senatorska_plt/street/map_518757112614909.jpg, refs/senatorska_plt/street/map_35758770917103612.jpg | yes | Square diamond-cut stone; open arcade with paired flat piers and dark backing. Upper rhythm [1.75, 1, 1.75, 1] repeated seven times, wide four-light openings alternating with single lights in two rows. |
| Trębacka return | Trębacka | 0 | refs/moliera/street/map_323795749324163.jpg | yes | Solid stone end in the photo. Lane view counts five bays, 2 / 4 / 1 / 4 / 2 lights; door, shop, small window, shop, small window below. Red blinds. |
| yard face and kick | inner block | 135 | none (no street-level photo reaches this side; read from the 3D view, 2026-12-26) | no | Warm plain plaster, three high square-window rows on the long run, short service return. |
| north end | balcony block | 180 | none (no street-level photo reaches this side; read from the 3D view, 2026-12-26) | no | Plain party wall meets the lower balcony building. |
| yard houses: long east front | inner courtyard | 90 | none (no street-level photo reaches this side; read from the 3D view, 2026-12-26) | no | Three rows on seven lower bays, four bays at the taller south end, and a small central triangular pediment. |
| yard houses: west party wall | car yard | 270 | none (no street-level photo reaches this side; read from the 3D view, 2026-12-26) | no | Blank beige firewall above the line of the eaves. |
| yard houses: long range south end | yard junction | 0 | none (no street-level photo reaches this side; read from the 3D view, 2026-12-26) | no | Taller short plaster gable above the four southern bays. |
| yard houses: long range north end | rear attachment | 180 | none (no street-level photo reaches this side; read from the 3D view, 2026-12-26) | no | Shorter plaster gable terminating at the rear attachment. |
| yard houses: low block south face | rear car yard | 0 | none (no street-level photo reaches this side; read from the 3D view, 2026-12-26) | no | White plaster with three square windows a floor; flat grey roof edge. |
| yard houses: low block west | service lot | 270 | none (no street-level photo reaches this side; read from the 3D view, 2026-12-26) | no | Plain white plaster and slim grey roof edge. |
| yard houses: low block north | service junction | 180 | none (no street-level photo reaches this side; read from the 3D view, 2026-12-26) | no | White plaster under the flat service roof. |
| yard houses: low block east | long range junction | 90 | none (no street-level photo reaches this side; read from the 3D view, 2026-12-26) | no | Short white return against the main yard range. |
| yard houses: north attachment east | garden | 90 | none (no street-level photo reaches this side; read from the 3D view, 2026-12-26) | no | Simple cream wall with the red-tile roof above. |
| yard houses: north attachment west | car yard | 270 | none (no street-level photo reaches this side; read from the 3D view, 2026-12-26) | no | Grouped openings on a cream return below a short hip. |
| yard houses: north attachment north | garden junction | 180 | none (no street-level photo reaches this side; read from the 3D view, 2026-12-26) | no | Short cream wall below the low red-tile roof. |
| yard houses: north attachment south | long range | 0 | none (no street-level photo reaches this side; read from the 3D view, 2026-12-26) | no | Plain service junction against the gabled yard house. |

## 4. Roof

Dark flat deck with seven low white-sided boxes, a recessed blue light well, a white chimney, one square hut and four small vents. Pale stone edge and green-patina gutter on the street faces.

## 5. Colour and material

Sandstone #d3c4a0, frames #3a332c, deck #54575b, pale cornice and green-patina metal. All faces use the shared building mesh and material codes.

## 6. Ground

The recessed shop wall and paired piers have collision. Small bollards in the arcade openings provide gaps for pedestrians and close the line to cars. All pier feet and bollards sample the terrain.

## 7. Night and hours

Night check: no night photo (the lane supplied daylight coverage and the orbit), family default

Family: screens and shop glass, office tower
Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | recessed arcade shops and two Trębacka shop windows | warm amber | dusk to dawn | kit_shop_pane with warm room layer |

By day and in rain: low south-west sun catches the diamond-cut stone and pale piers. Wet paving takes the warm shop colour.

## 8. Detail level and budget

L2, triangle budget 3000. Street and roof features carry the detail.

## 9. Parts

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| slab | two-level shell and recessed core | 125 m mapped axis | Moliera frontage | M_STONE | open arcade and flat roof |
| windows | four-light and single-light casements | two rows | opera and Trębacka | M_PANE | alternating rhythm |
| deck | flat deck with a hole and boxed plant | seven plant boxes | Trębacka half and mid-roof | M_STONE | roof equipment |
