# Proximo I and II (ul. Prosta 68 and Przyokopowa 26, Rondo Daszyńskiego): spec

Site keys `proximo1` and `proximo2` in `game/scripts/landmarks/shared.gd` (`SKINS` rows with `model`), built by `_build_proximo` in `game/scripts/landmarks/daszynski.gd`. Written 2026-12-24 from Google 3D Tiles (`refs/dasz_area/3dtiles/`) and Mapillary (`refs/proximo/street/`), reference only, never shipped.

Identity pin: OSM names "Proximo I" (centre x=-2906, z=412) and "Proximo II" (x=-2932, z=353), on the north-west side of Rondo Daszyńskiego, behind the red metro canopies.

## 1. Identity

1. Dark glass in **two-storey tiers** between thin black ledges, each tier dressed in tall upright fins, white and here and there cream, shifted from tier to tier (map_1162869694190538, map_246143757301578).
2. L-shaped blocks of about eleven storeys, with a lower link between the wings of Proximo I (3D view from above).
3. A set-back top storey over a pale ledge, then a dark mesh screen round the plant (3D view from above).
4. By dusk small white lamps stand in rows along the ledges (map_380712524145705).

## 2. Massing

3D check: refs/dasz_area/3dtiles/dasz_area_top.png 2026-12-24

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Proximo I at -2906, 412 | h 43.9 m, 79 corners, 99 x 68 m | two wings of 40 and 38 m walls, a 14 m link between them, crowns to about 43 m, screens to 45.6 m | fixed: split into the south wing, the east wing and the link |
| Proximo II at -2932, 353 | h 42.0 m, 94 corners, 67 x 94 m | an L of two wings, 38 m walls, crowns to about 41.4 m, screens to 43.6 m | fixed: split into two wings |

## 3. Facade, base to top

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| south-east | Rondo Daszyńskiego and ul. Prosta | 45 | refs/proximo/street/map_1162869694190538.jpg, refs/proximo/street/map_246143757301578.jpg | yes | glass ground floor with shops, six two-storey tiers between black ledges, close upright fins, some tiers with cream ones, dark roof screen |
| south | ul. Prosta | 0 | refs/proximo/street/map_380712524145705.jpg | yes | the same tiers at dusk with lamps along the ledges and lit shop fronts |
| north | ul. Karolkowa side, yard | 180 | none (no street photo reaches it; 3D views dasz_area_h000 and h315 read) | no | the same tiers |
| west | Przyokopowa | 270 | none (no street photo reaches it; 3D views dasz_area_h090 and h045 read) | no | the same tiers |

Base: 4.8 m glass ground floor. Middle: tiers of 6.8 m, a 0.5 m black ledge under each and a thin line at half height, fins 0.4 m wide every 2.7 m with every fifth left out. Top: a 0.5 m pale ledge, then the set-back storey of 3.4 m and a 2.2 m screen.

## 4. Roof

Grey deck with chillers, plant houses and ducts (`_roof_plant`) inside the dark screen, a bare walk along the edge of the set-back storey.

## 5. Colour and material

| Part | Colour | Material code |
| --- | --- | --- |
| Glass | #3d464d | M_GLASS |
| Ledges, ground floor frame | #262b2f | M_STONE, M_PAVILION |
| Fins | #d8dad8, #cfd2d1, #d3c39a | M_STONE |
| Top storey | #4c5459 | M_STONE |
| Pale ledge | #c2b9a6 | M_STONE |
| Screen | #5c6165 | M_STONE |

No new material or draw call.

## 6. Ground

The city's pavement runs to the glass; the car collision follows the mapped outline.

## 7. Night and hours

Night check: refs/proximo/street/map_380712524145705.jpg 2022-08-04

Family: office tower

Profile: `office_rows` (whole storeys lit, others dark)

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | glass ground floor | warm white | all night | M_PAVILION walls |

By day and in rain: the fins catch the low sun as a bright comb on the dark glass; the wet street mirrors the warm ground floor.

## 8. Detail level and budget

L2, triangle budget 2100 each (measured 1900 and 1971), most of it the fins.

Shots: `tools/turntable.sh proximo1`, `tools/closeups.sh proximo1`, the same for `proximo2`.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| wings | prisms | 38 to 40 m tall | the plans in PROX_PARTS | dark glass | 1, 2 |
| link | prism | 14 m tall | between Proximo I's wings | dark glass | 2 |
| tiers | ledges and lines | 0.5 and 0.35 m, every 6.8 m | round the wings | black metal | 1 |
| fins | upright bars | 0.4 x 6.3 m | on the tiers | white and cream | 1 |
| crown | set-back storey | 3.4 m tall, 1.3 m in | over the pale ledge | grey metal | 3 |
| plant | screen and units | 2.2 m screen | on the crown | greys | 3 |
