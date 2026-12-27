# Mazowieckie Biuro Planowania Regionalnego, the concrete-panel slab

## 1. Identity

Pinned by game position, not by name (F: "Mazowieckie Biuro Planowania Regionalnego w
Warszawie"; the street address is not confirmed in this pass, the bip.mbpr.pl contact page was
outside the allowed network): the 86 m concrete-panel slab centred at game x -1427, z -723
(52.2405 N, 21.0031 E), long axis 14 degrees east of north, its west face over a parking court
and its east face over the lot toward the avenue. Street View of the west face (pano
l83_cJ0RQN7TCJ0c7kcYPw, 2024-08) and of the blank south end (vJfNbwZi_UfO5Ugj0Hn_bw, 2017-08)
show it. Features: (1) one long grey panel slab of 16 storeys with ribbon windows and
spandrel bands, (2) a pale stair core between the long block and a lower south block, its
west face stepped back behind two dark full-height slits, (3) a blank white south end with one
narrow window slit, (4) shop glazing along the ground floor, (5) flat roofs with plant boxes.

## 2. Massing

3D check: refs/mbpr/3dtiles/mbpr_top.png 2026-12-20

Survey: `python3 -I tools/massing_parts.py -1450,-770,-1400,-675 --heights`. OpenStreetMap maps
the slab twice: one 51 m ring of 18 corners (86 x 15.6 m) and a 54 m ring of 8 corners (43 x 12 m)
standing inside it. The old city drew both, so a 54 m box poked 3 m out of the 51 m roof and its
walls doubled the slab's own: the "staircase" in the render. The site takes both rings and
draws one set of blocks cut from the big ring.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Slab ring at -1427, -723 | h 51 m, 18 corners, 86 x 16 m, 1289 m2; LoD2 roof levels 48 and 51 m | One slab: long north block, a taller stair core, a lower south block; the 3D top shows the three roofs and the mapped 1.7 to 2.3 m notches | fixed: three prisms cut from this ring at the notches, tops 51 / 54 / 48 m, notches kept |
| Inner ring at -1427, -723 | h 54 m, 8 corners, 43 x 12 m, 530 m2; LoD2 only a 4 m level | The same slab's middle, not a separate tower | fixed: dropped as a volume (it lies inside the slab); its 54 m survives as the core's top |
| Teatr Wielki wing to the north | beyond the zone | Dark low hall touching the slab's north end | not ours: separate mapped building |
| Courtyard houses to the west | beyond the zone | Brick tenements across the street | not ours: separate mapped buildings |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| west | parking court and the street | 270 | refs/mbpr/streetview/l83_cJ0RQN7TCJ0c7kcYPw_h080.jpg | yes | Grey panel grid, about 3.6 m bays, a window pair and a spandrel band per floor, pale core strip with two dark slits, shop floor with dark glazing |
| east | lot toward the avenue | 90 | refs/mbpr/streetview/CAoSF0NJSE0wb2dLRUlDQWdJQ2F4N2lObndF_h280.jpg | no | Same panel grid, 2.3 m recess in the main block, white pale core |
| south | Aleje side street | 0 | refs/mbpr/streetview/vJfNbwZi_UfO5Ugj0Hn_bw_h010.jpg | yes | Blank white end wall, one narrow dark window slit near the corner, low base with a door |
| north | service court | 180 | none (the only panorama facing it is an indoor restaurant sphere; 3D Tiles show the same blank end wall as the south) | no | Blank end wall |

Bay rhythm: `kit_rhythm(0.9, width - 0.9, [1] x round((width - 1.8) / 3.6))`, one `kit_panes` row
per 3.0 m storey (2.3 x 1.35 m), a `kit_shade` spandrel every second floor, two tall slits on the core.

## 4. Roof

Flat, dark grey felt `#5c5f64`, plant boxes in two staggered rows on the long block (nine pairs),
a taller lift head on the core, five boxes on the south block (3D top view).

## 5. Colour and material

Wall `#b9bbc0`, core `#cdced0`, spandrel `#9fa2a8`, shop base `#7f8187`, shop
glass `#46606c`, window glass `#2f3a45`, end wall `#e3e4e5`. M_STONE all round.

## 6. Ground

The slab stands on its mapped outline; the parking court and lots keep their bake. Collision follows
the three block rings at street level.

## 7. Night and hours

Night check: no night photo (none found for the slab; the scout still refs shows it lit as blue and orange chequerboard), family default

Family: office tower

Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| stairwells | the core's two slits | neutral white | evening | kit_panes (lit slits) |

By day and in rain: the pale core and the white south end catch the low sun, the grey panels go
darker and the dark shop glass shows the wet court.

## 8. Detail level and budget

L2 triangle budget 3000. Built: 1928 triangles before the end-wall panels.

```sh
python3 -I tools/facade_budget.py panes:480 shade:60 gateway:0 --base=900 --budget=3000
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| main block | prism with flat cap | 55 x 15.6 m, top 51 m | north to the core | M_STONE grey | Panel grid, east recess 2.3 m |
| core | prism with flat cap | 9.4 x 14 m, top 54 m | between the blocks | M_STONE pale | Two dark slits, lift head |
| south block | prism with flat cap | 22 x 15.6 m, top 48 m | south end | M_STONE grey | Blank white end wall with slit |
| shop floor | prism band | 4.2 m high | all three | M_STONE dark | Dark glazing bays, pale fascia |
| plant | boxes | 1 to 3 m | roofs | M_STONE | Air-handling boxes |
