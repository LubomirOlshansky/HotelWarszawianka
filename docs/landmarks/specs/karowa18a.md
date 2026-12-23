# Karowa 18a: spec

Identity pin: Karowa 18a, footprint centre x -463, z -952, on the north side of Karowa just above its bend; the street front faces south-east (house number plate "18A" by the passage in refs/karowa18a/1.jpg). Site key `karowa18a` (`_build_karowa18a` in `game/scripts/landmarks/srodmiescie.gd`), found by `KR_AT` on the unnamed OSM outline, kept for the streamed path by `tools/bake_sectors.py` SITE_AREAS. Part of F's modernism set (`docs/design/modernism-collection.md`, M3).

Refitted 2026-12-22 for the Karowa reel pilot (F likes this building most in the frame). The model of 2026-11-05 read as nine smooth vertical piers: its boxes nearly touched, its windows hid between them, it stood about 3 m too tall and its last bay came forward. Measured again on photo 1 (a straight-on front), checked against LoD2's decks and the 3D view.

## 1. Identity

Dąbrowski, Kuźmienko, Nowak and Sembrat's block of 1978. Judged first:

1. Nine columns of separate roughcast boxes, two storeys tall, hanging out of the wall.
2. Each column a storey off the next, like a brick bond.
3. A real, dark, open gap with a balcony between a box and the one below it.
4. White windows across the whole wall between the columns, set back in the roughcast, turning the corner onto each box's downhill side round one shared white post.
5. Three tall open-topped boxes in the wall's colour on a dark roof that drops a storey once and again at the end.

## 2. Massing

3D check: refs/karowa18a/3dtiles/karowa18a_top.png 2026-12-22

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| part at -465, -953, uphill part | h 30.7 m tag, LoD2 deck 30.6 | eight storeys over the ground floor, flat dark deck, u 0 to 18.6 | fixed: parapet 31.1, was 34.1 |
| the same outline, downhill part | LoD2 deck 27.8 to 28.1 | seven storeys, u 18.6 to the end | fixed: parapet 28.4, was 31.0 |
| the same outline, last bay at the street | LoD2 24.2 and 22.9 | six storeys, flush with the wall, a roof terrace 7 m deep in front of the taller rear | fixed: 24.7, flush, a terrace; was a full-depth block standing forward |
| three roof boxes | LoD2 34.3, 31.4 and 31.5 at the rear edge | about 6 x 6 m, 3.5 m over their decks, open tops, flush with stair bays on the rear | fixed: tall open boxes; were 1.8 m lids in the middle of the roof |
| part at -475, -963 | h 4.3 m, 29 x 20 m | a low dark flat roof in the court behind | not ours: the palace side's low building |
| Karowa 20 and Karowa 18 | their own parts | stand against both ends | not ours: neighbours |

The old report's "two terrace steps" of 31.5 and 27.8 m behind the front are the roof boxes and the deck between them: there are no rear terraces, only the one on the last bay.

Heights are map heights, since the floors run level while the street falls from 4.5 to 2.8. Storeys are 2.765 m. The wall stands at v -0.6, the box fronts at 0.95 (1.55 m out), the balcony backs at -2.0, the rear at -12.6.

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| south-east | Karowa | 45 | refs/karowa18a/1.jpg | yes | nine columns of boxes, eight and seven window rows, the last bay of six, shops, passage and three gates |
| north-east end | Karowa's bend | 90 | refs/karowa18a/2.jpg | yes | the downhill sides of the boxes, each with a corner window on its closed storey; the end wall above Karowa 18 |
| north-west | closed court behind the palace | 225 | none (closed court, only the 3D view h135) | no | six double windows a storey, three stair bays with small landing windows, blank under the roof boxes |

Base: dark glazed tiles to 7.0 over a grey stone plinth to 4.4, nine wood-framed openings uphill (the seventh the door), five downhill, the passage at u 19.1 to 22.6, gates at 1.1 to 4.8, 32.0 to 36.0 (brown) and 36.6 to 40.1, grey concrete to the low end.

Middle: columns every 4.51 m from u 1.25, boxes 2.4 m wide. A gap is as tall as a window (1.45 m, less a 0.1 m sill) and lies in the window row: even rows in the odd columns counted from one, odd rows in the others. So a box runs from one row's head to the sill two rows down. Its top is a parapet with a dark metal edge, the balcony floor 0.9 m under it, a door and window at the back. Windows are pairs in white frames, wall to wall between the columns, 0.12 m deep in the wall over a thin dark metal sill (photos 4 and 6). On a box's closed storey the window turns onto the downhill side: one light 1.2 m wide of the side's 1.55, so only a narrow pier of plaster stays at the box's edge, with one white post in the inner corner and one sill running round both halves (photos 2 and 3). The uphill side is blank. Beside a balcony the wall's window ends in a free white post. Half the corner lights have a pale blind part way down. One flat, the fifth storey at the low end, kept brown wooden frames (photo 1). Never a white bottom rail in the wall: from the reel's camera only the foot of those windows shows between the boxes, and the rail drew a dashed white line down the front.

Top: the parapet follows the boxes in and out at one height. No cornice.

## 4. Roof

From karowa18a_top.png: dark grey decks 0.5 m under the parapet, the step at u 18.6, the boxes at u 5.7 to 11.9, 19.4 to 25.7 and 32.2 to 38.3 from v -6.5 to the rear, each an open tray 1 m deep with a small window to the street, the terrace at u 41 to 43.9. The decks are mid grey, the lips of the street parapet and the balconies dark metal, the roof boxes' tops pale. On the decks (ortho.jpg): a satellite dish 1.9 m wide behind the parapet at u 35 and one of 1.1 m at u 12, both turned south, an aerial by the step and one at u 30 (photos 2 and 3), seven low vents at the back.

## 5. Colour and material

A pinkish tan, sampled lighter and less orange than the 2026-11 build (sunlit box in photo 4 #ceae95, photo 1 #ddc3ad, 3D view #e4bca6).

| Part | Colour | Material code |
| --- | --- | --- |
| Boxes, last bay, roof boxes | #d3b19b | M_STONE |
| Wall between the windows | #c3a18b | M_STONE |
| Rear and ends | #c9aa96 | M_STONE |
| Balcony holes | #3d302b | M_STONE |
| Undersides | #8d6f5e | M_STONE |
| Frames | #f4f2ec | M_STONE |
| Glass | #6b6f70 | M_PANE |
| Brown frames | #86553a | M_STONE |
| Blinds | #cfc7b8 | M_STONE |
| Dishes | #e6e4de | M_STONE |
| Shop glass | #8fa3ad | M_PAVILION |
| Tiles | #3f4448 | M_STONE |
| Base stone | #8c8a86 | M_STONE |
| Shop frames | #7a5534 | M_STONE |
| Roofs | #73747a | M_STONE |
| Parapet lips, sills | #4b4d51 | M_STONE |
| Roof boxes' tops, vents | #b9b3a8 | M_STONE |

No new material or draw call. The shop names in the photos (real) are left out.

## 6. Ground

The pavement, street lamps, bike stands and bollards are the street's own.

## 7. Night and hours

Night check: refs/karowa18a/night/karowa18a_night_1.jpg 2019-12-14

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | the uphill shop's nine tall windows, a row of white strips in a dark front | cold white | all night | M_PAVILION + 0.5 on each shop window |

By day and in rain: the front takes the morning and noon sun, with the boxes' shade falling downhill over the windows; at night the wet pavement carries the white strips of the shop.

## 8. Detail level and budget

L3, triangle budget 3900 (`check_mesh_quality.gd`), 3809 used. It was 3500 with 2895 used until 2026-12-23: the set-back windows (a sill, a head and a stile each) nine flower boxes and the things on the roof are the difference, still under half of the L3 limit and no new draw call.

Shots: F's frame (`--cam=-401.43,2.14,-938.58 --yaw=79.82 --pitch=-25.50 --size=167.50`), then `tools/turntable.sh karowa18a` and `tools/closeups.sh karowa18a`.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| balcony_boxes | separate hanging boxes | 2.4 m wide, 1.55 m out, two storeys less a window | nine columns, neighbours a storey apart | M_STONE | 1 boxes, 2 bond |
| balconies | `kit_deep_loggia` over a sunk floor | 2.4 x 1.35 m, 2.95 m deep | between a box and the next one down | M_STONE, M_PANE | 3 gaps |
| windows | framed pairs set back 0.12 m, corner windows round one post | 2.1 x 1.45 m, 1.2 x 1.45 m | between the columns on every row; the boxes' downhill sides | M_STONE, M_PANE | 4 windows |
| slab | walls to three heights | 43.9 x 12 m, tops 31.1, 28.4, 24.7 | v -0.6 to -12.6 | M_STONE | 5 roofline |
| roof_boxes | open-topped boxes over stair bays | 6.2 x 6.1 m, 3.5 m high | u 5.7, 19.4, 32.2, at the rear | M_STONE | 5 roofline |
| flower_boxes | `_kbox` hung on a balcony's parapet | 1.25 x 0.3 x 0.32 m | nine balconies, by hash | M_STONE, evergreens and heather | life |
| roof_things | two dishes, two aerials, seven vents | 1.9 and 1.1 m, 3.4 and 2.8 m, 0.84 x 0.64 m | on the decks | M_STONE | roof |
| terrace | sunk deck | 2.9 x 7.4 m | on the last bay | M_STONE | 5 roofline |
| garage_base | tiled box, plinth, gates | 43.6 m long, to 7.0 | under it all, 0.2 m back | M_STONE | base |
| shop_windows | wood-framed openings | 0.84 x 1.9 m, fourteen | the ground floor | M_STONE, M_PAVILION | base |
| rear_wall | six double windows a storey, small landing windows | 43.9 m long | v -12.6 | M_STONE, M_PANE | rear |
