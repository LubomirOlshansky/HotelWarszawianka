# Śliska 3

## 1. Identity

ul. Śliska 3, a block of flats of the 1960s at the corner of Śliska and Sosnowa, right behind the InterContinental. Footprint map outline 478, middle at x -1506, z 193; corners north-west (-1519.9, 179.6), north-east (-1503.2, 173.8), south-east (-1491.7, 206.3), south-west (-1508.4, 212.1). The number plate "3" is on the west front beside the pharmacy, at the Śliska corner (refs/sliska_3/photos/map_998349090697546.jpg).

1. A plain tall slab whose long fronts are a pale grid: cream piers and floor bands round sunken pinkish-grey panels.
2. In every panel one wide window and one narrow French door with a rail; the door changes side from floor to floor and from bay to bay, so the front reads as a checkerboard.
3. On the west front one bay is a staircase: a checkerboard of dark glass and pale panels over the whole height.
4. Nearly blank end walls, each split by a dark upright groove, with small square windows in a zigzag on both sides of it.
5. Shops along the foot (a pharmacy with a turquoise band) and one office floor with wide windows over them.

## 2. Massing

3D check: refs/sliska_3/3dtiles/sliska_3_top.png 2026-12-26, with the orbit views at 45, 90, 135, 180, 270 and 315 degrees.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Slab | one outline, 34.4 x 17.7 m, 50.5 m | one straight slab without setbacks: shop floor, office floor, 13 floors of flats, a low attic storey under a tall blank parapet | match |
| Lift house | none | a low hut in the middle of the roof, a little south of the centre, about 6 x 5 m and 2.5 m high | fixed: added |
| Roof frame | none | a box-like frame about 9 m long at the east edge near the south end, about 5 m high; its shadow on the roof is a lattice, so it is an open steel hoarding, not a room | fixed: added as an open lattice, no advert |
| InterContinental's podium | its own outlines | the tower and its low wing across the lane to the east | not ours: a separate landmark |

Levels over the pavement: shop floor to 3.9 m, office floor to 7.5 m, then 13 floors of 2.85 m to 44.55 m, the attic's low windows at about 46.2 m, top of the parapet 50.5 m.

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| West | Sosnowa | 270 | refs/sliska_3/photos/map_998349090697546.jpg; refs/sliska_3/photos/map_224081675743943.jpg | yes | six bays between cream piers, the fourth from the north is the stair bay; in each other bay a four-leaf window and a narrow French door with an upright-bar rail, sides swapped on every floor and in every next bay; an office floor of five-leaf windows between two pipe-like ledges; shop glass with a turquoise pharmacy band and grey piers |
| North | Śliska | 180 | refs/sliska_3/photos/map_224081675743943.jpg; refs/sliska_3/photos/map_1103779193433111.jpg | yes | bare grey render, an upright groove in the middle, one small square window a floor on each side of it in a zigzag, two larger windows on the first floor, the entrance and a flat canopy at the foot, pharmacy door by the west corner |
| East | the lane to the InterContinental | 90 | refs/sliska_3/photos/map_514962852872962.jpg; refs/sliska_3/photos/map_3021443328083650.jpg | no | the same grid of windows and doors as the west front, in shade; wide office windows and tall shop glass at the foot |
| South | Sienna | 0 | refs/sliska_3/photos/map_514962852872962.jpg | yes | the same blank end as the north: sand-grey render, the upright groove, small square windows in a zigzag |

West front from north to south: `kit_rhythm(0, width, [1, 1, 1, 1, 1, 1])`, bay 4 the stairs. East front: six bays read from the 3D view (270) and the 2008 photo; whether it has a stair bay could not be seen behind the InterContinental, so none is drawn.

The attic storey is a dark upright slit of low windows over a thin ledge in every bay, stairs included.

## 4. Roof

Flat grey felt with a pale kerb (sliska_3_top.png). Two parallel rows of small dark vents run along the middle, about nine in each. The lift house stands between them south of the centre. The steel frame stands at the east edge near the south end.

## 5. Colour and material

Read by eye from the photos of 7 September 2018 in low sun and the 3D view: piers and bands #ddd8cb, sunken panels #c4b6ae, end walls #b9b6ae, groove #8f8d88, window frames #f0efea, stair panels #cfd2d0, shop piers #6f726b, pharmacy band #1f9aa0, roof #6d7173. All walls are painted render.

## 6. Ground

Flat pavement on all four sides. The entrance is on the Śliska end. The slab collides. The pharmacy reads "APTEKA", a plain word, no brand.

## 7. Night and hours

Night check: no night photo (none found; Mapillary's here are all by day), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| stairwells | the west stair bay | cool white | all night | kit_stair_strip cool |
| letters | the pharmacy on the west front | turquoise-white | all night | kit_letters M_LAMP |

By day and in rain: the west grid goes warm in the afternoon while the ends stay flat; at night the stair column and the pharmacy sign are the fixed lights between scattered flats.

## 8. Detail level and budget

L2 exception (a 50 m slab with 143 flat bays on two full fronts, each a window and a French door: about 4,300 of it). Triangle budget 6000.

## 9. Parts

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| slab | prism | 34.4 x 17.7 x 50.5 m | outline 478 | M_STONE, panel colour | 1 |
| grid | flat piers and floor bands proud of the panels | piers 0.7 m, bands 0.45 m | long fronts | M_STONE, pier colour | 1 |
| flats | kit_home_window with four leaves, narrow door-window with a rail | 2.6 x 1.35 m and 0.85 x 2.2 m | 13 floors, long fronts, sides alternating | white frames | 2 |
| stairs | dark panes and pale panels in a checkerboard | one bay wide, half a storey each | west bay 4 | M_PANE, M_STONE | 3 |
| ends | groove, small square windows | groove 1.0 m wide, windows 0.55 m | north and south | render | 4 |
| shops | kit_shop_band, kit_letters | to 3.9 m | long fronts, the west corner of the north end | dark glass, turquoise band | 5 |
| offices | kit_casement five leaves, kit_ledge | 1.7 m high windows | 3.9 to 7.5 m, long fronts | white frames | 5 |
| attic | kit_ribbon low, kit_ledge | 0.7 m high | about 46.2 m, long fronts | dark glass | 1 |
| roof | kit_roof_parapet, lift house, vents, open lattice frame | see Massing | roof | felt, render, steel | 1 |
