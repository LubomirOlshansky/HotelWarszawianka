# Miodowa 26: spec

## 1. Identity

Miodowa 26, the classicist house beside the Field Cathedral, two wings, centre (-1182, -1614) and (-1187, -1632), map building 1844.

1. A salmon rusticated ground floor.
2. Tall framed windows on the first floor, square ones under the cornice.
3. A grey metal hipped roof.

## 2. Massing

3D check: refs/kv_top/3dtiles/kv_top_top.png 2026-12-23, with the closer views kv_a_n, kv_m_e; heights from the 2018 laser roofs.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Miodowa wing | 36 x 9.5 m | eaves 14 m, ridge 17.8 m | fixed: roof and height |
| Square wing | 23 x 9 m | the same eaves, joined at the corner | fixed: roof and height |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| South-west | Miodowa | 315 | refs/kr_m26/street/map_1037610328841318.jpg | yes | a long front: rusticated base, tall first floor, square top windows |
| North-west | the square | 225 | refs/kr_d22/street/map_2049636408510367.jpg | yes | the same order beside the cathedral front, a pediment further on |

## 4. Roof

Seamed metal, hipped, roof lights and one chimney.

## 5. Colour and material

Render #ecdcc4, base #dcae8c, metal #87929a. All in the shared building surface.

## 6. Ground

Stands on its own lowest ground. Collides on its mapped outlines.

## 7. Night and hours

Night check: no night photo (the street panoramas here are all by day), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | - | - | - | only the rooms' and shops' own windows light it |

By day and in rain: The metal roof shines after rain.

## 8. Detail level and budget

L2. Triangle budget 2600; measured 2161.

## 9. Parts

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| walls | kit walls | two wings | map outlines | render | 1 |
| windows | kit windows | three rows | street fronts | white frames | 2 |
| roof | hips | ridge 17.8 m | on the eaves | metal | 3 |
