# Miodowa 23: spec

## 1. Identity

Miodowa 23, the long block over shops where Miodowa meets Długa, centre (-1196, -1584), map building 800.

1. A long five-storey slab over a brown shop podium.
2. Tall strips of stair glass between white fins.
3. Balconies in every colour on the yard side.

## 2. Massing

3D check: refs/kv_top/3dtiles/kv_top_top.png 2026-12-23, with the closer views kv_m_e, kv_c_s; heights from the 2018 laser roofs.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Slab | 57 x 13 m | flat roof at 17.5 m | fixed: height and roof |
| Shop podium | 1.3 m in front of the slab | one storey, 5 m | fixed: height |
| End pavilion | 12 x 8 m at the south-east end | the same height as the slab | fixed: height |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| North-east | Miodowa | 135 | refs/kr_m23/street/map_1309196041360103.jpg | yes | brown shop fronts, four floors of beige render cut by tall stair glass |
| North-west | Długa | 225 | refs/kr_m23/street/map_1037610328841318.jpg | yes | the narrow end with a glass strip and corner balconies |
| South-east | the free end | 45 | refs/kr_m23/street/map_2127894201414893.jpg | no | a white blank wall with one glass strip |
| South-west | the yard | 315 | none (closed yard, no public photo) | no | read from the 3D view: balcony stacks of many colours |

## 4. Roof

Grey felt with vents and one lift house.

## 5. Colour and material

Render #e3d6bd, brown #6d4f44, white fins, felt #7b858b. All in the shared building surface.

## 6. Ground

Stands on its own lowest ground. Collides on its mapped outline and the podium.

## 7. Night and hours

Night check: no night photo (the street panoramas here are all by day), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | - | - | - | only the rooms' and shops' own windows light it |

By day and in rain: The shop glass mirrors a wet street.

## 8. Detail level and budget

L2. Triangle budget 4000; measured 3325. Exception over the L2 limit: the reel frame looks down on the whole house, so its roof and every side are built.

## 9. Parts

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| slab | kit walls | 57 x 13 x 17.5 m | map outline | render | 1 |
| podium | kit shop fronts | one storey | Miodowa side | brown and glass | 1 |
| stairs | kit glass strips | full height | Miodowa side | glass, white fins | 2 |
| balconies | kit balconies | stacks | yard | many colours | 3 |
