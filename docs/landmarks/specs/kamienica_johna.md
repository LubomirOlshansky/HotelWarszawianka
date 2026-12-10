# Kamienica Johna

## 1. Identity

The corner house at Krakowskie Przedmieście 89 turns from Plac Zamkowy into
Senatorska. Its cream pilasters, deep green shop canopy and low row of dormers
under a dark mansard identify it from the square. The rebuilt facade follows
the uncovered view in the 2016 Mapillary photographs, before the scaffold
wrap visible in the 3D Tiles. [Street view from the square](https://www.mapillary.com/app/?pKey=993604158043438)

## 2. Massing

3D check: refs/kp87_89/3dtiles/kp87_89_top.png 2026-12-05

Survey: `python3 -I tools/massing_parts.py -770,-1445,-730,-1405 --heights`.
Use the named 19-point outline for replacement, the four main corners for the
drawn shell, and the same party line as Prażmowskich. Heights are above grade.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Johna corner range at −746, −1437 | 25 × 13 m, 270 m², 19 corners, mapped wall 14 m, LoD2 roof bands 18/19/22 m | Shop floor, two plaster window storeys and a third residential level in the mansard. The mansard wraps the street corners | fixed: one shell with a 14.0 m eave, 17.6 m break and 21.3 m hipped ridge |
| Prażmowskich at −746, −1420 | 34 × 20 m, 531 m², 14 corners, LoD2 roof bands 5/17/20/22 m | Higher tiled ranges continuing south around the open court | not ours: separate whole site sharing the south party line |
| South-west wing at −762, −1408 | 15 × 9 m, 121 m², LoD2 roof bands 17/19 m | Lower wing farther down Senatorska | not ours: adjacent mapped wing |

## 3. Facade

Plac Zamkowy (north) uses `kit_rhythm` [1, 1, 1, 1, 1]. The east return
uses [1, 1, 1, 1], and the west (Senatorska) uses [1, 1, 1, 1].
The south party wall is [-1]. The piano nobile has tall cross-bar sashes
under cream lintels, with a shorter arched row under the cornice. Use slim
cream lesenes between bays on the north and east. Arches and the dark green
continuous canopy turn the square corner, with simpler arched bays on the
west. The green canopy stops at the party line.

## 4. Roof

Read the top and face180 views together. The dark orange-red lower slope is
steep, with five dormers across the north front and two on each return. The
upper pitch is shallower and hipped at the ends, with two broad pale stacks
and a small vent clear of the eaves. Set each dormer back on the lower slope,
with its base intersecting the pitch. The lower and upper pitches share the
entire break line. Prażmowskich owns the capped firewall at the common south
edge.

## 5. Colour and material

Wall pale plaster `#c7bda6`, accent cream `#e5d7b8`, frame warm ivory
`#f4f0e5`, with charcoal-green shop frames and canopy. Use the Old Town
`#93412b` terracotta darkened for the lower mansard and `#a24a30` darkened
for the upper roof. Use M_STONE for solids and M_PANE for upper windows.

## 6. Ground

Use the existing pavement on all three sides, with a shallow stone plinth,
arched shop doors and glass. The square steps and street belong to the map.

## 7. Night and hours

Night check: refs/kp87_89/photos/street/map_135057205323018.jpg 2020-06-21

Family: residential grid + screens and shop glass

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | square shop glazing under the north and east canopy | warm cream | dusk to late evening | kit_lobby |

By day and in rain: The east return catches morning light. Warm shop glass catches in the wet paving. The night reference covers the Senatorska approach. The square shop schedule follows the family default.

## 8. Detail level and budget

L2 triangle budget 1700, set from 1535 before modeling. Base includes the
mansard, dormers, plinth, canopy and surrounds.

```sh
python3 -I tools/facade_budget.py tenement_window:13 casement_dressed:13 gateway:13 shopfront:9 shade:6 chimney:3 --base=825 --budget=1700
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| corner_shell | skewed prism | 25 × 13 m, 14.0 m eave | between square and shared wall | M_STONE pale plaster | three street fronts |
| mansard | steep skirt with hipped cap | 17.6 m break, 21.3 m ridge | entire shell | M_STONE dark terracotta | two roof pitches |
| attic | kit_dormer and kit_chimney | five north, two east, two west, three stacks | inside the roof perimeter | M_STONE and M_PANE | occupied mansard |
| upper | kit_tenement_window, kit_casements, kit_lesenes | 5/4/4 bays, two masonry rows | north/east/west | cream, ivory and M_PANE | tall windows and pilaster rhythm |
| ground | kit_gateway and kit_lobby, pitched canopy | one shop floor | square and Senatorska | M_STONE and warm pane | arched shopfronts |
