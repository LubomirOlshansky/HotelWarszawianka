# Wronia 31 (ul. Wronia 31, corner of Grzybowska): spec

Site key `wronia31` in `game/scripts/landmarks/shared.gd` (`SKINS` row with `model`), built by `_build_wronia31` in `game/scripts/landmarks/daszynski.gd`. Written 2026-12-24 from Google 3D Tiles (`refs/dasz_area/3dtiles/`, `refs/f_dasz_ne/3dtiles/`) and Mapillary (`refs/wronia31/street/`), reference only, never shipped.

Identity pin: footprint centre x=-2627, z=193, east of Warsaw Spire's square across ul. Wronia, on the north side of ul. Grzybowska. The map gives the plot one height, 50.5 m; only the curved part is that tall.

## 1. Identity

1. A low block, about 25 m, with a grey metal frame round two-storey glazed bays (map_133780196054957, map_179538900735826).
2. A slim glass blade rising from it to about 50 m, round to the north-west and sharp to the south (3D view from above).
3. A planted roof on the low block in brown and olive patches (3D view from above).

## 2. Massing

3D check: refs/europejski/3dtiles/europejski_top.png 2027-01-01; the blade over the wider block with the planted step agrees.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| part at -2627, 193 | h 50.5 m, 38 corners, 55 x 47 m | a 25 m block over the whole outline and a 50.5 m blade over its north-west curve | fixed: split into block and blade |

## 3. Facade, base to top

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| south | ul. Grzybowska | 0 | refs/wronia31/street/map_133780196054957.jpg, refs/wronia31/street/map_179538900735826.jpg | yes | grey metal frame, two-storey bays of about 7 m each with thin dark mullions, glazed ground floor behind bushes |
| west | ul. Wronia | 270 | refs/wronia31/street/map_604773154714933.jpg | yes | the same frame seen past the neighbour; the blade's glass above |
| north | yard | 180 | none (yard side, no street photo; 3D view f_dasz_ne_frame read) | no | the blade's round front with pale fins |
| east | yard of the white homes | 90 | none (yard side, no street photo; 3D view dasz_area_h270 read) | no | the frame, the planted roof above |

Base: 5 m glass ground floor. Middle: grey bands 0.9 m every 8.6 m and posts 0.9 m every 7 m, thin mullions between. Blade: plain glass, pale upright fins every 1.5 m round the curve, a dark frame on the straight back. Top: pale band and a glass parapet of 2.4 m.

## 4. Roof

The low roof: three planted beds, brown to olive, kept 2 m from the blade and the edge. The blade: plant units behind the glass parapet.

## 5. Colour and material

| Part | Colour | Material code |
| --- | --- | --- |
| Glass | #41525f | M_GLASS |
| Low block's frame | #8b9092 | M_STONE |
| Mullions, blade's back | #262b2e | M_STONE |
| Fins | #a9b2b7 | M_STONE |
| Planted beds | #6b6a4a, #74704f, #7d6a50 | M_STONE |

No new material or draw call.

## 6. Ground

The city's pavement and the mapped building collision. The corner lobby backing is recessed so the entrance drawn by `europejski_fronts` can show its reception and warm ceiling. The separately placed east FROGS bay keeps its original wall.

## 7. Night and hours

Night check: no night photo (none on Mapillary), family default

Family: office tower

Profile: `office_rows` (whole storeys lit, others dark)

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | glass ground floor | warm white | all night | M_PAVILION walls |

By day and in rain: the blade takes the evening sun on its round front; the wet street mirrors the warm ground floor.

## 8. Detail level and budget

L2, triangle budget 1500 for the shell. The street-entry mesh is budgeted in `europejski_fronts`.

Shots: `tools/turntable.sh wronia31`, `tools/closeups.sh wronia31`.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| block | prism | 25 m tall | the mapped outline | glass, grey frame | 1 |
| frame | bands and posts | 0.9 m | round the block | grey metal | 1 |
| blade | prism | 25 to 50.5 m | north-west curve | glass, pale fins | 2 |
| garden | three beds | 0.25 m high | low roof | olive, brown | 3 |
| plant | units | 1 to 3 m | blade roof | greys | 2 |
