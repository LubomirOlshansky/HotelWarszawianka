# Długa 21 to 25, the red row: spec

## 1. Identity

Długa 21 to 25, the red row, the houses down the west side of Długa behind Komora Celna, centre (-1262, -1587), with the wing in the garden at (-1282, -1611).

1. One long red roof stepping down along Długa.
2. An orange middle house and a cream end house.
3. A low wing across the garden, joined by a gate link.

## 2. Massing

3D check: refs/kv_top/3dtiles/kv_top_top.png 2026-12-23, with the closer views kv_a_n, kv_a_s; heights from the 2018 laser roofs.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Orange house | 27 x 11 m | eaves 12.6 m, ridge 17.8 m | fixed: roof, eaves and colour |
| End house | 18 x 11 m | the same eaves, a hipped end | fixed: roof and hip |
| Garden wing | 28 x 17 m | hipped, lower, across the garden | fixed: roof and height |
| Gate link | a low link | one storey with a flat roof | fixed: height |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| South-east | Długa | 45 | refs/kr_redrow/street/map_493238265825567.jpg | yes | an orange plain front, three rows of windows, dormers over a moulded eave |
| South | the end house on Długa | 0 | refs/kr_d19/street/map_4153526568267721.jpg | yes | a cream house with rusticated corners and a red hipped roof |
| North-west | the garden | 225 | none (closed garden, no public photo) | no | read from the 3D view: plain walls, dormers |

## 4. Roof

Red tiles; dormers on the street and garden slopes, white chimneys.

## 5. Colour and material

Orange #d99463, cream #ece0c6, tiles #a3553f. All in the shared building surface.

## 6. Ground

Stands on its own lowest ground. Collides on its mapped outlines.

## 7. Night and hours

Night check: no night photo (the street panoramas here are all by day), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | - | - | - | only the rooms' and shops' own windows light it |

By day and in rain: The orange front is in shade until noon.

## 8. Detail level and budget

L2. Triangle budget 4600; measured 3881. Exception over the L2 limit: the reel frame looks down on the whole house, so its roof and every side are built.

## 9. Parts

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| walls | kit walls | four outlines | map outline | render | 1 |
| roofs | hips and a gable | ridge 17.8 m | on the eaves | tiles | 1 |
| dormers | kit_dormer | rows | both slopes | zinc and white | 1 |
| link | kit walls, columns | one storey | between the houses | render | 3 |
