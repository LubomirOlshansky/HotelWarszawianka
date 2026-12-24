# Plac pod Pergolami (Plac Powstańców Warszawy, north)

Site key `powstancow_pergola` (`_build_powstancow_pergola` in `game/scripts/landmarks/powstancow.gd`),
2026-12-22. The square over the underground car park opened in September 2026.

## 1. Identity

1. A long **white slatted roof** on V-shaped legs along the car park's ramp.
2. **Two glass pavilions** under it: the car park's stairs and lift, and the ventilation block.
3. A row of **upright white fins with climbing plants** at the ramp's edge.

## 2. Massing

3D check: refs/powstancow_pergola/ortho.jpg 2026-12-22 (no 3D view: Google's 3D Tiles show the square before the
works, seen again on 2026-12-22 in refs/hw_square/3dtiles). The size is from the city's published site
plan and the opening-day news photos.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Roof, u 20.5..67.5, v 40.6..50 | none | News photos: one flat slatted plane over both pavilions, about 4.7 m | fixed: new, 47 x 9.4 m |
| South pavilion (OSM 10974) at (-717, -156) | a box with garage doors | News photos: glass between dark frames | fixed: replaces the box |
| North pavilion (OSM 6714) at (-737, -182) | a windowless box | News photos: glass and metal mesh | fixed: replaces the box |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| West | the hotel | 90 | refs/powstancow_pergola/sw.jpg | yes | glass and mesh pavilions under the slatted edge |
| East | the ramp and the bank | 270 | refs/powstancow_pergola/sw.jpg | yes | upright fins with climbers, seen from behind |
| Ends | the paths | 0 | refs/powstancow_pergola/sw.jpg | yes | the thin edge of the slatted roof on its thin posts |

## 4. Roof

White slats across the short side between two edge beams; the sun falls through them in stripes.

## 5. Colour and material

White #dcdbd5, frames #2c2f33, glass #5f7580, mesh #9a9fa2. M_STONE, M_GLASS.

## 6. Ground

The paving, trees and paths are the map's (`tools/powstancow_square.py`), the beds, benches, coffee cart
and people the place script's (`game/scripts/plac_powstancow.gd`). Pavilions and legs stop a car.

## Night and hours

Night check: no night photo (the photos are from the opening day), family default
Family: screens and shop glass
Profile: glass_lantern

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | both pavilions | warm white | all night | M_GLASS night glow |

By day and in rain: at noon the slats draw stripes on the paving; in rain the pale granite darkens.

## 7. Detail level and budget

L1, 1266 triangles, budget 1700 (exception to L1's 1500: the slats).

## 8. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| roof | slats and beams | 47 x 9.4 m at 4.7 m | over both pavilions | M_STONE | 1 slatted roof |
| legs | V beams | 3.9 m | both long sides | M_STONE | 1 V legs |
| pavilions | glass boxes | 14.8 x 3.9 and 6.6 x 7.5 m | under the roof | M_GLASS | 2 pavilions |
| fins | upright slabs and leaves | 2 to 3 m | the ramp's west edge | M_STONE | 3 fins and climbers |
