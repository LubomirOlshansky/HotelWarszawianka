# Marszałkowska 138: spec

Marszałkowska 138 stands on the east side of Marszałkowska, centred at game x,z (-1050.9, -227.9), with its main face west (-0.94, 0.35). The theatre sign in `refs/m138/g3.jpg` identifies the entrance. Site `marsz138` in `game/scripts/landmarks/street_swietokrzyska.gd` replaces mapped building 202. It is quiet and carries no card.

## 1. Identity

1. Two projecting, three-bay porticos in two tiers. Thin square columns and iron rails stand before recessed French windows.
2. Nine axes of weathered grey limestone between the porticos, with paired rows of iron balconies.
3. A dark terrace cornice, set-back top wall and open loggia at either end. The pale link to no. 136 ends below the terrace.
4. A white, bulb-edged theatre marquee with black play lettering and the red triangle and theatre name above it.

## 2. Massing

3D check: refs/m138/marsz138_top.png 2026-12-31, a local top view from the GUGiK LoD2 roof-height grid. The supplied straight-on and oblique photos show the setbacks that the grid cannot resolve.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| main block at -1051, -228 | one 23-point outline, 71 x 20 m, mapped at 27.4 m | dominant 27–28 m roof bands over the main block | match: keep the map outline and a flat 27.4 m roof |
| pale link to no. 136 | south end of the same outline | 22 m band at the south end | fixed: split it at the mapped step and put the flat roof at 21.5 m |
| two porticos | two projecting edges, 10.1 and 10.3 m long | near the 22 m terrace level; the west photos show both recessed bays and decks | fixed: stone base to 8.4 m, decks at 15 and 21.7 m |
| terrace and corner loggias | included in the main outline | west photos show a continuous rail, set-back top wall and two open corners | fixed: approximately 1 m of setback along the main face and a roof over both voids |
| no. 136 and low north-east yard building | separate footprints | distinct roof volumes at both ends of the survey | not ours: keep their existing owners |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| west | Marszałkowska | 270 | refs/m138/t_842743077971250.jpg, refs/m138/t_3752103971693839.jpg, refs/m138/g1.jpg, refs/m138/g2.jpg | yes | twin porticos, nine main axes, two balcony rows, square mezzanine windows, marquee and shopfronts |
| north | north return by the street | 180 | refs/m138/t_1028216192111808.jpg | no | north corner and the edge of its upper loggia, with the return foreshortened |
| south | low link to no. 136 | 0 | refs/m138/oblique.jpg, refs/m138/t_841864104701069.jpg, refs/m138/t_1197524664632572.jpg | no | dropped roof at the pale link and the shared wall with the sister house |
| east | yard | 90 | none (yard walls are out of view in the supplied photos) | no | plain window columns on every wall longer than 5 m |

West rhythm from south to north is three link axes at 1.8, 6.5 and 10 m, one step axis, three portico bays, nine equal main bays, three portico bays and one narrow strip axis. Main balconies are on axes 2, 4, 6 and 8 on the first and third residential floors. The link has two balconies on its middle axis.

## 4. Roof

Flat grey roofs at 21.5 and 27.4 m. Sparse shared roof plant sits inside the roof edges. The west terrace stands at 21.7 m with a continuous iron rail along its stepped street edge.

## 5. Colour and material

| part | colour | material code |
| --- | --- | --- |
| weathered limestone | #c3bfb2 | M_STONE |
| pale link | #d6d0c0 | M_STONE |
| stone base | #aba79c | M_STONE |
| dark trim | #55584f | M_STONE |
| window frame | #e6e3d8 | M_STONE |
| roof | #686b6c | M_STONE |
| marquee face | #d9d7ce | M_LAMP |

All geometry uses the shared city building material and mesh.

## 6. Ground

Each entry takes its own threshold height from the pavement 0.5 m out from the wall. A double glazed theatre entrance and two lit poster cases sit below the marquee. South to north, the shops are KURTYNA, ANTRAKT with two white canvas awnings, PRASA I LOTTO with a blue awning, WIELKI SZEF and 24H. Plain stone entries sit on the link step and between the grill and the north portico. The car stops at the mapped footprint.

## 7. Night and hours

Night check: refs/m138/g3.jpg and refs/m138/night_2026.jpg (2026-11-28 drive).

Family: residential grid, neon and letters

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| screen | three marquee faces and two poster cases under the south portico | warm white and muted poster colours | dusk to dawn | M_LAMP quads |
| edges | top and bottom of the lightbox and poster frames | warm amber | dusk to dawn | M_LAMP quads |
| letters | TEATR TRÓJKĄT and triangle above the marquee | red | dusk to dawn | kit_letters and M_LAMP triangles |

By day and in rain: west light catches the projecting columns and canvas awnings. In the wet night view the marquee and the red letters are the main colour at the turn.

## 8. Detail level and budget

L3. Triangle budget 6500 in `check_mesh_quality.gd`, including the theatre and the full yard and roof.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| link | limestone walls and flat roof | 12.5 m front plus step, 21.5 m high | south end | M_STONE | link to no. 136 |
| porticos | square columns, cut-back walls and iron railings | 10.1 and 10.3 m wide, 8.4 to 21.7 m high | ends of the main wall | M_STONE | three French-window bays in each |
| main wall | casements, iron balcony runs and string course | 31.6 m frontage, four residential floors | between porticos | M_STONE and M_PANE | nine-axis rhythm |
| terrace | dark slab, iron rail and two corner loggias | slab at 21.7 m and cornice at 27.4 m | above the main block | M_STONE | setback silhouette |
| theatre marquee | three-sided lightbox, pixel lettering and bulb rows | 10 x 1.3 x 0.9 m, 3.3 to 4.6 m above the entrance pavement | south portico base | M_LAMP and M_STONE | name and play title |
| storefronts | display panes, doors, fascias and canvas awnings | independently graded openings | along Marszałkowska | M_PAVILION and M_STONE | street-level shop rhythm |
