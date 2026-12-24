# Długa 19: spec

## 1. Identity

Długa 19, a 1960s block of flats along the east side of Długa, centre (-1238, -1559), map building 799.

1. A long six-storey slab with blank white ends.
2. Three stacks of brown loggias on one long side.
3. Three glazed stair lights on the flat roof.

## 2. Massing

3D check: refs/kv_top/3dtiles/kv_top_top.png 2026-12-23, with the closer views kv_a_s, kv_c_top; heights from the 2018 laser roofs.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Slab | 50 x 13.5 m | flat roof at 16.6 m, three glazed lights and two ribs on it | fixed: height and roof |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| North-west | Długa | 225 | refs/kr_d19/street/map_2280291305661111.jpg | yes | six storeys, brown loggia stacks between pale strips of windows |
| South-west | the end gable | 315 | refs/kr_d19/street/map_4153526568267721.jpg | no | a blank white end wall |
| South-east | the yard | 45 | none (closed yard, no public photo) | no | read from the 3D view: loggia stacks and stair windows |

## 4. Roof

Grey felt, 0.35 m under a raised kerb; three white-barred glass lights over the stairs, two low ribs, vents.

## 5. Colour and material

White ends, render #e3d6bd family, brown loggia panels, felt #7b858b. All in the shared building surface.

## 6. Ground

Stands on its own lowest ground. Collides on its mapped outline.

## 7. Night and hours

Night check: no night photo (the street panoramas here are all by day), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | - | - | - | only the rooms' and shops' own windows light it |

By day and in rain: The loggias shade their own windows.

## 8. Detail level and budget

L2. Triangle budget 3700; measured 3110. Exception over the L2 limit: the reel frame looks down on the whole house, so its roof and every side are built.

## 9. Parts

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| slab | kit walls | 50 x 13.5 x 16.6 m | map outline | render | 1 |
| loggias | kit loggias | three stacks | long side | brown panels | 2 |
| stair lights | glazed boxes | 4 x 3 m | roof | glass and white bars | 3 |
