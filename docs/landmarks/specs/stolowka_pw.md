# Stołówka Centralna Politechniki Warszawskiej

## 1. Identity

At Rektorska 2, the canteen has a long low plan, an upper dining room
with blue-green glazing that turns the east corner, steps beneath the
overhang and a much plainer west service end. The university lists a bistro,
offices and archives in the building.
[Warsaw University of Technology](https://www.pw.edu.pl/kampus/stolowka-centralna)

## 2. Massing

3D check: refs/stolowka_pw/3dtiles/stolowka_pw_top.png 2026-12-01

The local Tiles source log dates the capture to 2026-12-03.
Map survey uses `python3 -I tools/massing_parts.py -1055,1624,-945,1694 --heights`.
Use the named Stołówka Centralna outline (−1024.3, 1652.7) with its
long axis (0.99910, 0.04243) east-southeast. Keep the two end steps in plan.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Main dining and office block | Named 15-corner, 70 × 25 m outline, 1609 m². Tag 7.6 m, LoD2 deck around 12 m | Two levels × 3.7 m over a partly exposed basement, with a taller dining floor, a broad grey roof and an upper corner overhanging the entrance | fixed: 11.6 m hall roof and inset ground floor at east and south |
| West service end | Stepped west corner within the named ring | Lower flat service volume with a small raised grey plant room | fixed: 10.1 m charcoal roof and plant room to 11.8 m |
| Southwest shoulder | Western notch of the named ring | Small green-grey deck between the service corner and the south face of the dining room | fixed: shoulder steps down to 8.8 m |
| Roof monitors | Small bumps on the LoD2 deck | Six small pale square monitors in a straight line down the main roof | fixed: six low roof volumes up to 12.4 m |
| ITC west wing at −1006, 1626 | 59 × 20 m part, h 10.9 m, LoD2 about 16–18 m | Taller wing enclosing the roofed court north of the service end | not ours: existing ITC west wing |
| ITC east wing at −969, 1630 | 59 × 18 m part, h 10.9 m, LoD2 about 16–18 m | Taller matching wing with a dark roof along Rektorska | not ours: existing ITC east wing |
| ITC court | Separate mapped range north of the survey | Glazed central hall fills the ground between the taller wings | not ours: existing ITC court |
| ITC north pavilion | Named range north of the survey | Taller flat-roofed front on Nowowiejska | not ours: existing ITC front |
| Small part at −1048, 1661 | h 4.3 m, 35 m² | Low detached utility structure west of the canteen grounds | not ours: separated by the access lane |
| Small part at −989, 1640 | h 4.3 m, 71 m², distinct LoD2 run | Low service volume by the north path and ITC | not ours: outside the canteen outline |
| ITB | Named outline south of the canteen | Long low slab with a raised roof spine | not ours: separate site in this row |
| Electronics | Named outline east of the canteen | Tall comb across Rektorska | not ours: separate site in this row |

## 3. Facade

The entrance end on Rektorska has an upper ribbon of 13 full-height
glazed bays wrapping onto the long south wall. Set the end rhythm to
`[1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -0.6]` and use slim pale
frames with a narrow transom across the upper glass. Below, use three
groups of dark glazing around the central stair and recessed entry.
The long south face has about 30 narrow glazed modules in two rows with
the western interruption for the service wall. Use
`[3 × 1, -0.45, 15 × 1, -0.10, 15 × 1]` as the plan from west to east,
with three punched casements in the service area and ribbon or curtain
glazing on the dining floor. The lower floor shows paired casements
and small basement panes. The rear uses a simpler window grid.
[Rektorska entrance photograph](https://fotopolska.eu/706900,foto.html)
[South elevation, bonczek_hydroforgroup](https://fotopolska.eu/2400437,foto.html)

## 4. Roof

The top and southwest orbit show a dark grey low roof, a row of six
light-edged square monitors on the dining block and a plant enclosure
at the west end. Use a slightly cooler charcoal roof over the service
end. The 3 m plan recess at the north side of the east shoulder reads
as a small step in the roof perimeter.

## 5. Colour and material

Use warm grey aggregate concrete `#a9a094`, charcoal-brown base
`#6c665c` and pale aluminium frames `#d2dad7`. Use blue-green dining
glass `#537980`, with grey membrane `#575c61` on the main roof.
Use M_STONE, M_PANE and M_PAVILION.

## 6. Ground

The broad Rektorska steps lead to the entry beneath the upper volume.
Leave space in front of the door and at the recessed east ground floor.
Keep the loading side and the lane past the southwest corner clear.

## 7. Night and hours

Night check: no night photo (searches by site name and Rektorska address yielded daylight photos and interior listings), family default

Family: screens and shop glass

Profile: retail_podium

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | recessed entry above the east steps | warm cream | dusk to closing | kit_lobby with closes enabled |

By day and in rain: The south ribbon reflects the sky and the west service wall warms at sunset. The wet steps pick up the east entrance light in the evening.

## 8. Detail level and budget

L2 triangle budget 770. The kit plan counts 732 triangles. Review the
Phase 1 roof and entrance overhang from the top and orbits before the
Phase 2 facade and light sheet.

```sh
python3 -I tools/facade_budget.py ribbon:2:30 casement_dressed:18 panes:26 curtain:2:18 shade:8 canopy:1 shopfront:1 --base=220 --budget=770
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| hall | stepped flat prism with recessed base | 70 × 25 m overall, roof to 11.6 m | Rektorska end and south side | M_STONE aggregate concrete | Wide overhanging dining floor |
| service | lower stepped prism, flat grey cap | west end to 10.1 m | west side of named outline | M_STONE | Lower opaque service end |
| monitors | six shallow rectangular boxes | each about 2.7 × 2.4 m | one row across dark dining roof | M_STONE grey and pale edges | Repeated skylight profile |
| front | kit_ribbon, kit_curtain, kit_casements, kit_shade | two levels | east return and south face | M_PANE and M_STONE | Continuous dining glass and smaller office panes |
| entrance | steps and kit_lobby | one low strip below the overhang | east entry | M_STONE and M_PAVILION | Bistro arrival from Rektorska |
