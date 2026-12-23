# Świętojerska 9: spec

## 1. Identity

Świętojerska 9, the teachers' training centre behind the court garden, centre (-1203, -1816); its door and number plate 9 are on Świętojerska.

1. Two parallel three-storey wings.
2. Ribbon windows in cream bands.
3. A low hall between the wings.

## 2. Massing

3D check: refs/kv_top/3dtiles/kv_top_top.png 2026-12-23, with the closer views kv_sw9, kv_n; heights from the 2018 laser roofs.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| West wing | 46 x 15.5 m | flat roof at 11.8 m | fixed: height and roof |
| East wing | 46 x 15.5 m | the same height | fixed: height and roof |
| Hall | 18 x 14 m between them | one storey | fixed: height |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| North | Świętojerska | 180 | refs/kr_sw9/street/map_476607200322929.jpg | yes | a plain rendered end wall with the door, a grey canopy and a dark plinth |
| South | the court garden | 0 | none (behind the garden trees, no public photo) | no | read from the 3D view: ribbon windows in cream bands |

## 4. Roof

Light grey felt with a raised kerb and vents.

## 5. Colour and material

Render #ead9ab, ends #e3ac98, felt #8792a0. All in the shared building surface.

## 6. Ground

Stands on its own lowest ground. Collides on its mapped outlines.

## 7. Night and hours

Night check: no night photo (the street panoramas here are all by day), family default

Family: residential grid

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | - | - | - | only the rooms' and shops' own windows light it |

By day and in rain: Mostly behind the trees of the garden.

## 8. Detail level and budget

L2. Triangle budget 4700; measured 3924. Exception over the L2 limit: the reel frame looks down on the whole house, so its roof and every side are built.

## 9. Parts

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| wings | kit walls | 46 x 15.5 x 11.8 m | map outlines | render | 1 |
| windows | kit ribbons | three floors | long sides | white frames | 2 |
| hall | kit walls | one storey | between the wings | render | 3 |
