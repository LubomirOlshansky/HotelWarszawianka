# Detached municipal office west of Wierzbowa

## 1. Identity

Free-standing municipal office between the Wierzbowa city offices and the hotel, game x −1063, z −1000. The projecting stair interrupts the long north ribbons. Site key `ratusz_biuro` in `game/scripts/landmarks/wierzbowa.gd`.

## 2. Massing

3D check: checked against the 3D view by the lane session 2026-12-26, niecala_w_h000.png to niecala_w_h225.png (six headings at 45° intervals), top view niecala_w_top.png.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Office [816] | 345 m² and 14.2 m map height, measured LoD2 roof about 17 m | Five rows, projected stair bay and flat brown-grey deck | fixed: separate stair projection and deep white rim |
| Western hotel | Separate mapped hotel | Separate building west of the office | not ours: existing puro_hotel site |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| North | access frontage | 180 | none (no street-level photo reaches this side; read from the 3D view, 2026-12-26) | no | Five bands interrupted by a slightly projecting stair with narrow vertical glazing. |
| South | yard | 0 | refs/niecala_blok/street/map_795351637757582.jpg | yes | Five long horizontal bands across the grey-beige wall. |
| East | towards the Ratusz | 90 | none (no street-level photo reaches this side; read from the 3D view, 2026-12-26) | no | Plain plaster end below the deep white roof rim. |
| West | towards the hotel | 270 | none (no street-level photo reaches this side; read from the 3D view, 2026-12-26) | no | Plain end with the small red-brown service box above. |

## 4. Roof

Flat brown-grey deck behind a substantial white rim, with three vents and a red-brown service box near the west corner.

## 5. Colour and material

Grey-beige plaster `#bdb5a7`, brown-grey roof `#766e67`, white rim `#f3eee0`. Shared building material throughout.

## 6. Ground

A terrain-sampled foundation and perimeter colliders include the projecting north stair.

## 7. Night and hours

Night check: no night photo (the supplied reference pack has no matched night view of this site).

Family: office tower
Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| edges | long north and south window bands | neutral and warm white | office evening then a late cleaning row | `kit_ribbon` and `kit_night("office_rows")` |
| stairwells | slits in the north projection | neutral white | dusk and scattered office ranks | `kit_stair_strip` |

By day and in rain: Low sun picks out the wide rim. Rain brings up the contrast between dark ribbons and pale plaster.

## 8. Detail level and budget

L2, triangle budget 1200 triangles maximum. The mesh check measured 686 triangles. Hero sides carry the reel detail. One shared mesh with zero added materials, lights or draw calls.

Vent count and positions, stair projection depth and sparse end-wall windows are estimates.

## 9. Parts

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| walls | stepped wall shell and rim | five rows, 16.3 m roof, 0.64 m rim | all four sides | M_STONE | distinct stair projection |
| panes | ribbons and stair slit | five horizontal bands, narrow stair strip | both long sides and north stair | M_STONE / M_PANE | office rows |
| roof | flat deck with vents and west equipment box | 0.91 m service box | above white rim | M_STONE | roof silhouettes |
