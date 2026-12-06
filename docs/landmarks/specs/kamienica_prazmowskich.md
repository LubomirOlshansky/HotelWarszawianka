# Kamienica Prażmowskich

## 1. Identity

Dom Literatury at Krakowskie Przedmieście 87 has a five-bay Rococo facade,
a central stack of dark iron balconies and a sculpted crest cutting into the
orange-red roof. The deep western range faces Senatorska.
[Dom Literatury exterior](https://mwfc.pl/lokacja/dom-literatury-w-warszawie/)

## 2. Massing

3D check: refs/kp87_89/3dtiles/kp87_89_top.png 2026-12-05

Survey: `python3 -I tools/massing_parts.py -770,-1445,-730,-1405 --heights`.
Use the named 14-point outline for replacement. The roof ranges define a U
around the courtyard, which continues south between the neighbouring houses.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Prażmowskich at −746, −1420 | 34 × 20 m, 531 m², 14 corners, mapped wall 14 m, LoD2 pitched bands 17/20/22 m | Four facade levels over the base of the court and three steep tiled ranges around it. Bright ridge continues across the head of the court | fixed: connected U-shaped roof with 15.3 m eaves and a 22.1 m ridge, keeping the courtyard open |
| West range | Long Senatorska edge of the named outline | Seven bays over arched ground openings, three dormers visible above | match: steep gable and inward court pitch |
| East range | Krakowskie Przedmieście edge, with small facade offsets | Five bays around the Rococo crest with two flanking dormers, tiled pitch to the court behind | match: steep gable and inward court pitch with crest over the middle bay |
| Court head and stair | 5 m LoD2 patch in the court, within the mapped boundary | Narrow flat-capped stair projection with tall grouped glazing and court visible below it | fixed: model the glazed stair and leave the remainder open |
| Johna at −746, −1437 | 25 × 13 m, 270 m², LoD2 bands 18/19/22 m | Dark mansard on the square | not ours: separate whole site along the north party line |
| South-west wing at −762, −1408 | 15 × 9 m, 121 m², LoD2 roof bands 17/19 m | Lower wing continues the west court wall | not ours: abutting neighbour keeps its measured roof |

## 3. Facade

Krakowskie Przedmieście uses `kit_rhythm` [1, 1, 1.2, 1, 1], with a tall
central gateway, iron balconies on the centre axis, tall first-floor sashes,
and the shortest windows nearest the cornice. Senatorska uses [1.06, 1, 1,
0.95, 1, 1, 1.06], counted as seven bays from orbit h090. The party ends use
[-1]. Use plain grouped panes on the inner faces and a tall shaft of panes
over the stair landing at the court head.

## 4. Roof

The top and h000 views show the inner pitches coming down to the court.
Join them to the cross roof at two valleys with shared vertices. Three
dormers are on the Senatorska slope and two flank the crest on the east.
The house shares a capped plaster firewall with Johna. Four plaster stacks
break the tiled silhouette near the ridges. Close both ends with gables,
and close the wall and roof at each eave around the court.

## 5. Colour and material

Wall pale ochre plaster `#d8c498`, accent warmer carved stone `#a78b66`,
window frame ivory `#f5f0df`. Use warm cream `#eadbb8` on the Rococo
crest and dark iron for the balconies. Old Town `#c05a34` and `#b4502e`
for the roof. M_STONE walls and roof, M_PANE upper sashes.

## 6. Ground

Keep Krakowskie Przedmieście’s central arched doorway and flanking shop glass
on the pavement. Keep the south end of the inner court open between the
ranges.

## 7. Night and hours

Night check: refs/kp87_89/photos/street/map_135057205323018.jpg 2020-06-21

Family: residential grid + screens and shop glass

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | shop openings flanking the Krakowskie Przedmieście gateway | warm cream | dusk to late evening | kit_lobby |

By day and in rain: Morning sun picks out the Rococo crest and the balconies. The east glazing makes small warm reflections in wet paving. The night reference faces the west side, so the east shop hours follow the family default.

## 8. Detail level and budget

L2 triangle budget 1850, set from 1696 before modeling. Base includes the roof
planes, dormers, staircase, firewall and the relief above the centre bay.

```sh
python3 -I tools/facade_budget.py tenement_window:22 casement_dressed:14 gateway:3 shopfront:12 balcony_run:3 lesenes:1:6 panes:40 shade:6 chimney:4 --base=720 --budget=1850
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| west_and_east | two skewed street ranges | 18–20 m on street | Senatorska and Krakowskie Przedmieście | M_STONE pale ochre | U-shaped court |
| court_head | glazed flat-capped stair | about 5.5 m wide | back of court | M_STONE and M_PANE | tall stair light |
| roofs | joined gabled slopes, dormers and chimney stacks | 15.3 m at eave to 22.1 m at ridge | three ranges | M_STONE orange-red tile | valleys beside court and stepped roofline |
| firewall | capped masonry wall | across party line | north, against Johna | M_STONE plaster | separates roofs |
| upper | kit_tenement_window, kit_casements and kit_balcony_run | five east and seven west bays, three rows | square and Senatorska | carved stone, ivory and iron | Rococo central axis |
| crest | curved plaster head and crown blocks | one central bay | above east cornice | M_STONE cream | sculpted skyline |
| ground | kit_gateway, kit_shopfront and kit_lobby | one shop floor | both street fronts | stone and warm glass | arched base |
