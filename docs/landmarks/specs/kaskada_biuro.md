# Kaskada (al. Jana Pawła II 12, corner of ul. Sienna): spec

Site key `kaskada_biuro` (`kaskada` was an old boat) in `game/scripts/landmarks/shared.gd` (`SKINS` row with `model`), built by `_build_kaskada` in `game/scripts/landmarks/daszynski.gd`. Written 2026-12-24 from Google 3D Tiles (`refs/kaskada/3dtiles/`, `refs/f_onz_nw/3dtiles/`) and the map's LoD2 roof; reference only, never shipped. Street photos: Mapillary (`refs/kaskada/street/`, `refs/jp2_13/street/`). It replaces street block 30621661, which was one green box.

Identity pin: OSM name "Kaskada", footprint centre x=-1628, z=239, on the east side of al. Jana Pawła II, the second block south of Rondo 1. The name is on the west front in the 3D view (kaskada_h090).

## 1. Identity

1. Sea-green glass that cascades down to the yard side in terraces, each under a sloping sea-green eave (kaskada_h090, kaskada_h180).
2. Pink stone screens with rows of dark windows in front of the lower storeys (kaskada_h000, kaskada_h180).
3. A square glass turret with a low pyramid roof on the corner by the avenue (kaskada_h000, kaskada_h090).

## 2. Massing

3D check: refs/kaskada/3dtiles/kaskada_top.png 2026-12-24

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| part at -1628, 239 | h 47.2 m (tag), LoD2 26 to 38 m in steps, 7 corners, 56 x 32 m | stone to about 22 m, three glass storeys stepping back from the yard, a turret to about 38 m | fixed: body, three terraces, turret, five stone screens; the 47.2 m tag is not used |

## 3. Facade, base to top

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| south | ul. Sienna's tenements | 0 | refs/jp2_13/street/map_1053348533676443.jpg | yes | the long pink screen, a paler one over it, a tall one at the east end, glass between |
| west | al. Jana Pawła II | 270 | refs/kaskada/street/map_403684515277435.jpg, refs/jp2_13/street/map_1430557482317755.jpg | yes | a pink screen with the name, the turret at its south end, the terraces' ends |
| north | yard and car park | 180 | none (3D view kaskada_h180 read) | no | one long pink screen, three terraces over it |
| east | car park | 90 | none (3D view kaskada_h270 read) | no | plain dark glass with sea-green lines |

Base: glass ground floor of 4.2 m. Middle: floor lines every 3.6 m. Top: three terraces at 26.6, 30.4 and 34 m.

## 4. Roof

Grey terraces and deck, plant units, two sea-green screens 2.8 m tall; the turret's pyramid is 5 m.

## 5. Colour and material

| Part | Colour | Material code |
| --- | --- | --- |
| Glass | #2c5652 | M_GLASS |
| Floor lines, posts | #2f8d81 | M_STONE |
| Eaves, screens, pyramid | #3aa394 | M_STONE |
| Stone screens | #b57f71, #c99c8c | M_SKIN S_PUNCHED |

No new material or draw call.

## 6. Ground

The city's pavement; the car collision follows the mapped outline.

## 7. Night and hours

Night check: refs/kaskada/street/map_220343732885180.jpg 2020-10-23, about 19:35: the office windows are dark, the ground floor and its lamps glow warm

Family: office tower

Profile: `office_rows` (whole storeys lit, others dark)

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | glass ground floor | warm white | all night | M_PAVILION walls |

By day and in rain: the wet street mirrors the warm ground floor.

## 8. Detail level and budget

L2, triangle budget 900 (721 measured).

Shots: `tools/turntable.sh kaskada_biuro`, `tools/closeups.sh kaskada_biuro`.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| body | prism | 22 m tall | the whole plan | glass | 1 |
| terraces | three prisms with eaves | 4 m each | stepping back 3.6 m from the yard | glass, sea-green metal | 1 |
| screens | five boxes | 21.6 and 25.2 m tall | south, west, north | pink stone | 2 |
| turret | prism and pyramid | 9.5 m square, 38 m | south-west corner | glass, sea-green metal | 3 |
