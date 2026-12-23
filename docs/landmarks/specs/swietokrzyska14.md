# Świętokrzyska 14 (Mazowiecka corner)

Site key `swietokrzyska14` (`_build_swietokrzyska14` in `game/scripts/landmarks/powstancow.gd`), 2026-12-23.
The brown-tiled block of flats that closes Plac Powstańców's view to the north.

## 1. Identity

1. **Brown ceramic tiles with single white tiles** scattered in staggered rows.
2. A **white arcade** of twelve square columns with shops deep in its shade.
3. A **white storey behind one long balcony** between the arcade and the tiles.

## 2. Massing

3D check: refs/swietokrzyska14/3dtiles/swietokrzyska14_top.png 2026-12-23

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Main block, 45.2 m on Świętokrzyska | LoD2 flat roof 28 m over the ground (OSM guess: 24.1 m) | flat roof, 28 m | fixed: 28 m on the LoD2 outline |
| West stub to the yard, 13 m | LoD2, same height | same roof, 18 m deep | match |
| East stub along Mazowiecka, 13 m | LoD2, same height | same roof, 18 m deep | match |
| Arcade | none | open, about 4.4 m deep, 6 m high | fixed: the ground floor is set back behind the columns |
| Low hall in the yard | LoD2, 1 storey | white, round-ended | not ours: left as the map draws it |
| North wing on Mazowiecka | LoD2 | lower grey house | not ours: a neighbour, left as the map draws it |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| South | Świętokrzyska and the square | 0 | refs/swietokrzyska14/b_a.jpg, refs/swietokrzyska14/b_b.jpg | yes | eleven bays, arcade, long balcony, four storeys of white casements in tiles, small attic windows |
| East | Mazowiecka | 270 | refs/swietokrzyska14/brown2.jpg | no | the same tiles, four columns of windows, shop glass below |
| West | the garden | 90 | refs/swietokrzyska14/brown1.jpg | no | tiles and windows between trees |
| North | the yard | 180 | none (closed yard, 3D view only) | no | the same tiles, plain columns of windows |

Heights over the ground: arcade 6.0, balcony 7.1, tiles from 10.7, window sills 11.5, 15.75, 19.15, 22.35, attic 26.6.

## 4. Roof

Flat, a white coping, phone masts along the front edge and one advertising board over the east bays. The board
carries our own radio station, KEBAB FM 87,3.

## 5. Colour and material

Tiles #a85c45, white tiles #e3d6c6, white storey and columns #e9e4d8, arcade wall #e2d2ab, frames #eeebe4. M_STONE,
M_PANE, M_PAVILION.

## 6. Ground

The paving is the map's. The set-back wall stops a car; the columns stand on the pavement without a collider.

## Night and hours

Night check: no night photo (Street View is by day), family default
Family: residential grid, screens and shop glass
Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | the street lamps' light on the walls | warm | all night | kit_flood(FLOOD_SOFT) |
| screen | nine shop bays of the arcade | warm and cool white | all night | M_PAVILION lit glass |
| lobby | under the arcade's ceiling, the wall washed | warm | all night | M_LAMP, M_STONE_LIT |
| letters | the roof board | cream and pink | all night | M_LAMP and Neon |

About four flats in ten stays lit all night (`flats_late`, a late-hours form of flats_warm).

By day and in rain: the low sun warms the tiles; the wet pavement mirrors the lit arcade.

## 7. Detail level and budget

L2, budget 3600 triangles (exception to L2's 3000: every white tile is drawn).

## 8. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| body | prism | the LoD2 outline, 6 to 28 m | whole | M_STONE #a85c45 | 1 tiles |
| flecks | quads | 0.4 x 0.16 m, every 1.55 x 1.28 m | all tiled walls | M_STONE #e3d6c6 | 1 white tiles |
| columns | boxes | 0.9 x 0.9 x 6 m, twelve | the south front | M_STONE #e9e4d8 | 2 arcade |
| arcade_wall | prism | 4.4 m back | ground floor | M_STONE #e2d2ab | 2 arcade |
| shops | quads | 3.1 x 4.5 m, nine | the arcade's back wall | M_PAVILION | 2 arcade |
| doors | quads and discs | 1.5 x 2.6 m, round window 1.5 m | bays 3 and 8 | M_STONE, M_PAVILION | 2 round windows |
| balcony | box and rail | 45 x 0.9 m | 7.1 m | M_STONE | 3 long balcony |
| casements | frames and panes | 1.6 to 2.1 x 1.9 to 2.5 m | eleven bays, five rows | M_PANE | 1 windows |
| roof_kit | beams, boxes, board | six masts, board 10.2 x 3.1 m | the roof | M_STONE, M_LAMP | roof |
