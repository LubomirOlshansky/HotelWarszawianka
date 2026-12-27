# Hala Mirowska: spec

Site key `mirowska` (`_build_mirowska` in `game/scripts/landmarks/mirowska.gd`, both halls through `_hm_hall`). Rewritten
2026-12-24 for the reel frame of Plac Mirowski: the November model was red brick with a pale roof, neither is true.

## 1. Identity

Stefan Szyller and Czesław Domaniewski's twin market halls, 1899-1901. The western hall, to aleja Jana Pawła II.

1. **Sand-coloured brick with red-brown bands**, big round-headed windows between piers that rise over the cornice.
2. **A dark stepped roof**: lean-to aisles, a high glazed row, the nave, and a second glazed row under the lantern.
3. **Two crowned gables** with a huge three-part lunette between square turrets.
4. **A dark glass gallery in a red frame** across the west end, with the hall's name on its roof edge.

## 2. Massing

Frame: origin at the south-west corner, u east along the long side (axis 0.970, -0.242), v north. 97.4 x 43.6 m.

3D check: refs/hm_halls/3dtiles/hm_halls_top.png 2026-12-24 (also hm_halls_h000 to h315, hm_mirowska_top.png)

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Outer walls | 331 small parts, 10 m | walls to 9.5 m, piers and crests over them | fixed: one hall |
| Two-storey ranges at the short ends | low annex, 4 m | 8.2 m deep, as high as the walls | fixed: both ends |
| Aisles, nave and lantern | one gable to 14.5 m | lean-to aisles, nave over a glazed row, lantern over another, dark felt and sheet | fixed: three steps |
| Gables with turrets | thin gables, pyramid caps | stepped gable with a round window, square turrets with corner posts, no caps | fixed: rebuilt |
| West gallery | none | glass storey in a red frame over the brick arches, out over the pavement | fixed: new |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| North | Plac Mirowski | 0 | refs/hala_mirowska/streetview/WKDOKCipG7qPjH6WMECOhw_h156.jpg | yes | crest and entrance in the middle, three-light arched windows between piers |
| West | aleja Jana Pawła II | 90 | refs/hala_mirowska/streetview/vQNKFKQLA1zB2Mi0WsV-6w_h078.jpg | yes | red-framed glass storey over brick arches, the name on the roof |
| East | the market lanes | 270 | none (closed in by the stalls; the twin hall's same side is in the photos) | no | gates under a wide lunette, as on the twin hall |
| South | the green bazaar | 180 | none (only the 3D view, trees and stalls in front) | no | the same bays as the north side |

West end: ten small brick arches, over them the glass gallery with thirteen dark posts and the letters HALA MIROWSKA.
Long side: eleven arched bays between piers, the entrance with a scrolled crest in the middle, two storeys of small
windows in the corner parts. Short side: a wide lunette over the gates, small arches upstairs, wide arches below.

## 4. Roof

Dark felt (#4a4d53) on the aisles with hatches and vents, dark sheet (#565a61) on the nave, a slightly lighter
lantern (#62666d). No red tile and no pyramid caps anywhere.

## 5. Colour and material

Brick, piers and red-brown bands are `HM_BRICK`, `HM_PIER`, `HM_BAND`; balls and coping `HM_STONE`; glass #39434b in
pale frames. All M_STONE and M_GLASS: no new material and no extra draw call.

## 6. Ground

Parked cars stand nose-in along the north wall (the ground pass). Two billboards moved to the hall's corners, off its glass front. The outline stops the car. The card stays.

## Night and hours

Night check: refs/hala_mirowska/night/hall_227024328867218.jpg 2026-12-24 (from the avenue in rain: only a kiosk's sign is lit, the hall is a dark mass)
Family: neon and letters
Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| letters | the name on the west gallery's roof edge | warm white #e6e3da | dusk to dawn | kit_letters, M_LAMP |

By day and in rain: the low sun catches the crowns and the glazed rows; the wet avenue mirrors the red frame.

## 7. Detail level and budget

L3, triangle budget 4800 (3990 measured, plus about 20 %).

## 8. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| walls | 4 walls with piers, cornice | hall outline x 9.5 m | the foot | M_STONE | 1 brick |
| windows | round-headed panes with brick arches | 2 to 3.4 m wide | every bay | M_GLASS | 1 windows |
| roofs | aisles, nave, lantern | 9 m aisles, nave between | 9 to 19 m | M_STONE | 2 stepped roof |
| glazed rows | 2 bands with posts | about 1.5 m high | under nave and lantern | M_GLASS | 2 stepped roof |
| gables | 2 stepped walls with lunettes | nave width | behind the end ranges | M_STONE, M_GLASS | 3 gables |
| turrets | 4 square towers with corner posts | about 5 m | gable corners | M_STONE | 3 turrets |
| gallery | red box with a glass front | 43.6 x 6.6 m | west end, 4.4 to 11 m | M_STONE, M_GLASS | 4 gallery |
| letters | pixel letters | 1.9 m | gallery roof edge | M_LAMP | 4 name |
