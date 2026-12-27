# Laboratorium (Zamek Ujazdowski): spec

Site key `ujazdowski_lab` (`game/scripts/landmarks/ujazdowski.gd`, `_build_ujazdowski_lab`). Built on 2026-12-24 with
the castle beside it (F: the castle as a reel place). Before that the house was a plain mapped box with an orange roof.
Sources: Google 3D Tiles (`refs/ujazdowski/3dtiles/`, `refs/uj_top2/3dtiles/`), GUGiK LoD2, Google Street View
(`refs/ujazdowski/streetview/`). All local reference, never shipped.

## 1. Identity

The long white outbuilding south of the castle, the art centre's gallery and stage (Laboratorium):
1. One low white storey under a steep red tile roof as tall as the wall.
2. A roof with a flatter lower part, small dark dormers on both slopes, five white chimneys on the ridge.

## 2. Massing

3D check: refs/uj_top2/3dtiles/uj_top2_top.png 2026-12-24, with the castle's orbits.

Frame: origin at the north-west corner (453.2, 1641.6), u across (16.4 m), v along (50.2 m).

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| house | 16.4 x 50.2 m, one height | white storey, eave about 5.6 m, ridge about 12.8 m, hipped ends | fixed: was a plain box |
| castle | the block to the north | towers and copper roof | not ours: site ujazdowski |

## 3. Facade, base to top

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| west | the lane from the forecourt | 270 | refs/ujazdowski/streetview/vqYZAz4XGIcE5k0S7qBkTw_h090.jpg | yes | single windows with fanned stone heads and sills, pale grey-white plaster, dormers over them |
| north | the castle's south wall | 0 | refs/ujazdowski/streetview/lKrGy15IMVpJHF4qABU7Aw_h110.jpg | no | the short end under the hip |
| east | the lawn | 90 | none (seen only from the garden; built from the 3D view) | no | the same row of windows |
| south | the park | 180 | none (behind trees; built from the 3D view) | no | the short end |

Plain plaster, a low stone foot, a thin cornice. Windows in pairs of leaves with stone heads.

## 4. Roof

Red tiles: a steep lower part to a break at 9.8 m, a flatter upper part to the ridge at 12.8 m, hipped ends. Small
pointed dormers on both long slopes, five plastered chimneys.

## 5. Colour and material

Plaster `#ece7dc`, tiles `#97493f`, stone and trim as the castle's. The city's own surface (M_STONE, M_GLASS); no new material
or draw call.

## 6. Ground

Car walls follow the outline. The lanes and lawns round it are the map's.

## 7. Night and hours

Night check: no night photo (none in the store, Commons refused the search on 2026-12-24), family default
Family: floodlit stone
Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | none | none | none | a low outbuilding in the castle's shade; its windows follow the profile |

By day and in rain: the afternoon sun lights the red west slope; the wet lane mirrors the white wall.

## 8. Detail level and budget

L1, triangle budget 1500 (681 measured, one site mesh).
Shots: `tools/turntable.sh ujazdowski_lab`.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| walls | prism, foot and cornice | 16.4 x 50.2 m, 5.6 m high | the outline | M_STONE | 1 |
| roof | two pitches with hipped ends | ridge 12.8 m | over the walls | M_STONE tiles | 2 |
| dormers | pointed boxes | about 1.6 m wide | both long slopes | M_STONE, M_GLASS | 2 |
| chimneys | boxes | 1 m | ridge | M_STONE | 2 |
| windows | casements | 1.2 m wide | long sides | M_GLASS | 1 |
