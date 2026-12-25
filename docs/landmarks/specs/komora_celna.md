# Komora Celna (Miodowa 24): spec

## 1. Identity

Komora Celna (Miodowa 24), the old customs house on the corner of Długa and Miodowa, centre (-1246, -1611), map building 798. It faces plac Krasińskich to the north-east.

1. A two-storey pale house on an ochre rusticated base.
2. A steep red hipped roof with two rows of dormers.
3. White chimneys on the ridge.

## 2. Massing

3D check: refs/kv_top/3dtiles/kv_top_top.png 2026-12-23, with the closer views kv_a_n, kv_a_s; heights from the 2018 laser roofs.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Main house | an outline 27 x 17 m | eaves 11.8 m, ridge 18.8 m, hipped at both ends | fixed: a real roof instead of a flat block |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| North-east | Miodowa and the square | 135 | refs/kr_komora/street/map_3963264740636855.jpg | yes | two storeys of framed windows over an ochre base, a moulded eave |
| South-east | Długa | 45 | refs/kr_komora/street/map_1732611777921096.jpg | yes | the same order along Długa, dormers on the roof over it |
| North-west | the garden | 225 | refs/kr_komora/street/map_1324115996540472.jpg | no | a plain side behind trees |

## 4. Roof

Red tiles, hipped, two rows of dormers to each long side, white chimneys on the ridge.

## 5. Colour and material

Render #e9dfcd, base #dfc48c, trim #f3ece0, tiles #a3553f. All in the shared building surface.

## 6. Ground

Stands on its own lowest ground. Collides on its mapped outline.

## 7. Night and hours

Night check: no night photo (the street panoramas here are all by day), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | - | - | - | only the rooms' and shops' own windows light it |

By day and in rain: The long roof slope faces the afternoon sun.

## 8. Detail level and budget

L2. Triangle budget 3600; measured 3052. Exception over the L2 limit: the reel frame looks down on the whole house, so its roof and every side are built.

## 9. Parts

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| walls | kit walls | 27 x 17 m, 11.8 m | map outline | render | 1 |
| roof | hip | ridge 18.8 m | on the eave | tiles | 2 |
| dormers | kit_dormer | two rows | both slopes | zinc and white | 2 |
| chimneys | boxes | 1 m | ridge | white | 3 |
