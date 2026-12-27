# Pomnik Powstania Warszawskiego: spec

Site key `pomnik_powstania` (`game/scripts/landmarks/plac_krasinskich.gd`). Written 2026-11-02 from 14
Commons photos; rebuilt 2026-12-23 for the reel frame, when the first version's slabs stood too high and
too narrow and its steps ran the wrong way.

## 1. Identity

The Warsaw Uprising Monument (Wincenty Kućma, architect Jacek Budyn, 1989) on Plac Krasińskich, centre
(-1234, -1696), at the foot of the Supreme Court's green colonnade, facing the square to the south-east.

1. **"Szturmujący"**: bronze insurgents larger than life running out of a broken brick wall.
2. **Two leaning slabs of pale granite** over dark bronze ruins: the short one lifts a sharp corner to the
   west, the long one falls from its high end to the ground beside the colonnade.
3. **"Przejście kanałami"**, 22 m south: a priest and soldiers going down into a sewer manhole.
4. A wide terrace of pale stone with dark stripes, and long low steps to the square.

## 2. Massing

3D check: refs/kv_top/3dtiles/kv_top_top.png 2026-12-23, with the closer views kv_mon and kv_mon2; plan from the 2025 orthophoto.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| West slab | not mapped | 9 m long, its corner 6.5 to 8 m up, underside 3 to 5 m | fixed: lower and wider |
| East slab | not mapped | 14 m long, 9.3 m at the high end down to 2.9 m | fixed: lower, one end on the ground |
| Bronze ruins | not mapped | 2.4 to 6.4 m, under and between the slabs | fixed: height |
| Terrace | an outline of the monument | about 40 x 25 m, up to the colonnade | fixed: outline |
| Steps | not mapped | 31 m long, along the square | fixed: direction |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| South-east | the square | 45 | refs/kr_mon/street/map_142939934469751.jpg | yes | fighters before bronze ruins, two grey slabs overhead, long steps to the square |
| North-west | the court | 225 | none (behind the monument, no public photo) | no | read from the 3D view and the orthophoto: the slabs' tops and a paved strip |

## 4. Roof

None. From above the slabs' tops read darker than their edges.

## 5. Colour and material

All M_STONE (the shared building surface). Granite #f1efe8 with darker tops, pale stone #bfbebb, setts
#7b797c, bronze #47413a and #312c27.

## 6. Ground

The terrace stands on the highest ground under it, the steps share out the drop to the square. The terrace
with its steps collides, so does the manhole group. The planted bed has a low granite kerb, junipers and
flowers. The bed's trees are map data.

## 7. Night and hours

Night check: refs/pomnik_powstania/photos/06.jpg 2026-11-02 (a dusk photo from Commons, on the Mac)

Family: floodlit stone

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | four up-lights before the bronze | #ffb066 | all night | M_LAMP prisms |

By day and in rain: the wet steps and slabs shine beside the dark bronze.

## 8. Detail level and budget

L3. Triangle budget 4600; measured 3565.

## 9. Parts

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| terrace | prism, stripes | 40 x 25 m | `PK_TERRACE` | pale stone, setts | 4 |
| steps | 5 long treads | 31 x 0.88 m | the square side | pale stone | 4 |
| slabs | upright solids with sloping tops | 9 and 14 m | `_pk_slabs` | granite | 2 |
| ruins | brick wall, ribs, leaning beams | 2.4-6.4 m | `_pk_bronze` | bronze | 1 |
| fighters | beams and prisms | 2.75 m | `PK_FIGHTERS`, ten | bronze | 1 |
| wreaths | prisms, candles | 1.1 m | top step | green, red, white | 1 |
| kanaly | wall, priest, three soldiers, manhole | 2.5 m | `PK_KANALY` | bronze | 3 |
| bed | kerb, junipers, flowers | 30 x 10 m | `PK_BED` | granite, soil | 4 |
