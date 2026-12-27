# Hala Gwardii: spec

Site key `gwardii` (`_build_gwardii` in `game/scripts/landmarks/mirowska.gd`, both halls through `_hm_hall`). Rewritten
2026-12-24 for the reel frame of Plac Mirowski: the November model was red brick with a pale roof, neither is true.

## 1. Identity

Stefan Szyller and Czesław Domaniewski's twin market halls, 1899-1901. The eastern hall, a boxing hall for decades; its renovation has not begun (May 2026).

1. **Sand-coloured brick with red-brown bands**, big round-headed windows between piers that rise over the cornice.
2. **A dark stepped roof**: lean-to aisles, a high glazed row, the nave, and a second glazed row under the lantern.
3. **Two crowned gables** with a huge three-part lunette between square turrets.
4. **An old dark timber canopy** along the north and east pavements.

## 2. Massing

Frame: origin at the south-west corner, u east along the long side (axis 0.970, -0.242), v north. 96.8 x 44.1 m.

3D check: refs/hm_halls/3dtiles/hm_halls_top.png 2026-12-24 (also hm_halls_h000 to h315, hm_mirowska_top.png)

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Outer walls | 331 small parts, 10 m | walls to 9.5 m, piers and crests over them | fixed: one hall |
| Two-storey ranges at the short ends | low annex, 4 m | 8.2 m deep, as high as the walls | fixed: both ends |
| Aisles, nave and lantern | one gable to 14.5 m | lean-to aisles, nave over a glazed row, lantern over another, dark felt and sheet | fixed: three steps |
| Gables with turrets | thin gables, pyramid caps | stepped gable with a round window, square turrets with corner posts, no caps | fixed: rebuilt |
| Canopy to the north and east | none | a dark strip along the pavement | fixed: new |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| North | Plac Mirowski | 0 | refs/hm_st_plac/street/map_483989482808287.jpg | yes | crest, arched windows, crowned gable over the roof |
| East | the car park and Plac Żelaznej Bramy | 270 | refs/hm_st_plac/street/map_1165250995782097.jpg, refs/hm_st_plac/street/map_3873213949381462.jpg | yes | crowned gable with the huge lunette, two storeys below |
| West | the market lanes | 90 | refs/hm_st_plac/street/map_1197532300681094.jpg | yes | the same gable over the stalls |
| South | the park and the tarps | 180 | none (tarps and trees stand in front; the 3D view) | no | the same bays as the north side |

Long side: eleven arched bays between piers, the entrance with a scrolled crest in the middle, two storeys of small
windows in the corner parts. Short side: a wide lunette over the gates, small arches upstairs, wide arches below.

## 4. Roof

Dark felt (#4a4d53) on the aisles with hatches and vents, dark sheet (#565a61) on the nave, a slightly lighter
lantern (#62666d). No red tile and no pyramid caps anywhere.

## 5. Colour and material

Brick, piers and red-brown bands are `HM_BRICK`, `HM_PIER`, `HM_BAND`; balls and coping `HM_STONE`; glass #39434b in
pale frames. All M_STONE and M_GLASS: no new material and no extra draw call.

## 6. Ground

The market's tarps lean on its south side (`mirow_stalls`). The outline stops the car. The card stays.

## Night and hours

Night check: no night photo (Street View and Mapillary are by day), family default
Family: floodlit stone
Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | none | none | none | closed before its renovation: no light of its own in any photo |

By day and in rain: the low sun catches the crowns and the glazed rows; the wet pavement mirrors the brick.

## 7. Detail level and budget

L2 (no night photo of this hall was found, so it is not claimed as L3), triangle budget 5450, an exception:
the hall is 97 m long and one builder draws both twins (4520 measured, plus about 20 %).

## 8. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| walls | 4 walls with piers, cornice | hall outline x 9.5 m | the foot | M_STONE | 1 brick |
| windows | round-headed panes with brick arches | 2 to 3.4 m wide | every bay | M_GLASS | 1 windows |
| roofs | aisles, nave, lantern | 9 m aisles, nave between | 9 to 19 m | M_STONE | 2 stepped roof |
| glazed rows | 2 bands with posts | about 1.5 m high | under nave and lantern | M_GLASS | 2 stepped roof |
| gables | 2 stepped walls with lunettes | nave width | behind the end ranges | M_STONE, M_GLASS | 3 gables |
| turrets | 4 square towers with corner posts | about 5 m | gable corners | M_STONE | 3 turrets |
| canopy | sloping deck on posts | 3 m and 2.6 m deep | north and east walls, 3.4 m | M_STONE | 4 canopy |
