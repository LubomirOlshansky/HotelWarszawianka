# Ośrodek Sportowy Inflancka 8

The municipal sports complex north of Inflancka, west of the offices and south of the rail line. The air dome is at (-2336, -2370), the lap pool at approximately (-2280, -2382). Owner `landmarks/inflancka.gd`. The street set for the pools has an empty source index.

## 1. Identity

- A pale inflated pool cover on a low kerb.
- Open summer leisure basins and a separate marked lap pool with sand-coloured paving.
- Bright slide tower and an open sand court in a tree-lined site.

## 2. Massing

3D check: refs/inflancka_pools/3dtiles/inflancka_pools_top.png and refs/inflancka_pools/3dtiles/inflancka_pools_h000.png 2026-12-26. They show the summer: the dome is down and the open pool lies under it.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| air dome | mapped shell containing -2336,-2370 | obscured by trees and other roofs in the available oblique | differs in visibility. Keep the existing 11 m white fabric form from the November build. |
| leisure pools | three circular basins on one paver deck | bright outdoor water group beside the tree belt | match the prior positions, preserve the yellow-tan deck and coloured basins |
| lap pool | 25 by about 12 m and separate deck | long blue rectangle in the open pool group | match the mapped alignment |
| slide and volleyball court | separate deck end and sand area | outlines too distant for small parts | match prior model dimensions, retain the low silhouette |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| Outdoor pools | the children's pool looking south to the lap pool | 180 | refs/inflancka_pools/photos/tvn24_basen_inflancka.jpg | yes | June 2026: orange decks, pale blue basins with a darker rim, black bar fences, the red slide and the green tube beside the lap pool, lawns and tall trees behind |
| South | Inflancka entrance | 0 | none (no street images in the pools pack) | no | Guess. Low door volume and entry light against the pale dome kerb. |
| East | pool deck and GBC | 90 | none (no street images in the pools pack) | no | Guess. Continue the low kerb and use a restrained visible air plant beside the dome. |
| West | sports grounds | 270 | none (no street images in the pools pack) | no | Guess. Pale fabric shoulder and neutral kerb follow the entrance side. |
| North | trees and rail cutting | 180 | none (no street images in the pools pack) | no | Guess. Fabric rises unbroken above the kerb. The outdoor equipment stays low. |

## 4. Roof

The pale fabric is broken into shallow seam courses. Air handlers stay at the foot on a low curb. The nearby trees block a detailed view of the dome in the GBC oblique. See the previous source record in `dekalog_estate.md` for the original photos and orthophoto used by the November model.

## 5. Colour and material

The prior source record supplies white #eef0ec over a neutral kerb #c9c7c0, yellow-tan #e1c35c and #d9b85a decks, blue #41c3e6 lap water and green and red slide elements. A new shade-free street sample is unavailable. These colours use the shared building material.

## 6. Ground

Two low pool decks, pale rims, a five-line lap pool, the slide supports and course, and the sand court follow the committed alignment. Low rail runs mark the deck edge. The dome and its low vestibule have street-height collision. The vestibule and plant layout are guesses pending a door-side photo.

## 7. Night and hours

Night check: no night photo (no street images in the local pools pack), family default

Family: screens and shop glass

Profile: public_dark

| element | where | colour | hours | kit |
| --- | --- | --- | --- | --- |
| lobby | Indoors at the vestibule | pale amber | dusk to dawn | kit_display_window |
| edges | door head | muted neutral white | dusk to dawn | kit_edge_line |

The summer pools, slide and sand court stay dark after closing. The night entry treatment is a family default.

By day and in rain: the off-white ridge catches low sun first. In wet weather the canopy shades the glass and the nearby paving picks up a small pool of warm door colour.

## 8. Detail level and budget

L2. 1174 triangles measured, budget 1409, within the 7000 site cap for the dome, summer decks, slides, rail and entrance.

## 9. Parts

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| IP1 | inflated shell on a low prism | 11 m over a 1.1 m kerb | west of summer pools | pale fabric and concrete | roof |
| IP2 | pools and low deck slabs | 25 m lap and three leisure basins | to the east and northeast of dome | water colours and sand paving | outdoor pools |
| IP3 | tower, straight chute and spiral | 6.5 m deck | lap pool end | painted steel | water slides |
| IP4 | kit_railing and court posts | 0.95 m rails and low net | exposed deck and sports court | steel | pool edge |
| IP5 | kit_display_window, kit_canopy, kit_edge_line | low vestibule | southeast dome face | existing stone and glass codes | entrance |
| IP6 | kit_cooling_row | two units | dome kerb | steel | air equipment |
