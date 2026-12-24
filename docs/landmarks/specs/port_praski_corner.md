# Port Praski's corner: the Latarnia tower and Port, Okrzei 2

Part of site `port_praski` (`_pp_latarnia` and `_pp_okrzei2` in `game/scripts/landmarks/praga.gd`; looks
`latarnia_frame` and `okrzei2` in `PP_BLOCKS`), 2026-12-24. The district's spec is port_praski.md.
Latarnia stands at x 379, z -1581 (building 6749, Okrzei / Wybrzeże Szczecińskie); Okrzei 2 at
x 417, z -1610 (building 6748), east of it.

## 1. Identity

1. **Latarnia**: a dark brown brick tower with tall dark windows.
2. Balconies **cut into its south-west corner**, timber inside, glass fronts.
3. An **open crown** of brick piers and beams with plant inside.
4. **Okrzei 2**: eight storeys of white panels with grey floor bands, warm orange-brown walls in the court corner,
   balcony stacks, a set-back terrace and many roof units.

## 2. Massing

3D check: refs/kl_corner/3dtiles/kl_corner_top.png 2026-12-24

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Latarnia, about 17 x 14 m | h 27.4 m | Taller than mapped: a tall ground floor, seven floors and an open crown | differs: built to 30 m from the street photo's floor count, a judgement |
| Okrzei 2, an L of about 900 m2 | h 27.4 m | Eight storeys, the L round a green court, a flat pale roof with many units | match: 27.4 m on the outline, the south-west 7 m a floor lower |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| Tower south-west | the river road and the corner | 45 | refs/kl_brick/street/map_1571541304264220.jpg | yes | the corner balconies, tall windows, the open crown |
| Tower south | the path and the entrance | 0 | refs/kl_brick/street/map_2253485522064439.jpg | yes | PORT PRASKI over a timber-slatted entrance, two corner balconies |
| Block south-east | the court over the brick podium | 315 | refs/kl_okrzei1a/street/map_1364432942174982.jpg | yes | white panels over a tall brick wall with a glass rail |
| Block north-west | Okrzei | 135 | refs/kl_okrzei1a/street/map_144655214310065.jpg | no | white grid of windows over a dark ground floor |

## 4. Roof

Latarnia: a dark deck inside the brick frame with grey plant boxes. Okrzei 2: flat pale, about two dozen units.

## 5. Colour and material

Tower brick #785549, frames #2b2521, timber #8a3f2c. Block white #d9d6ce, bands #a6a6a3, orange #a75636, ground floor #4a4441.

## 6. Ground

Collision on both outlines. The podium wall and the court garden are not modelled.

## Night and hours

Night check: refs/kl_brick/street/map_1571541304264220.jpg 2026-12-24 (a dusk photo)
Family: residential grid
Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| crown | Latarnia: a strip under the top beam, behind the piers | white | all night | M_PAVILION wall in _pp_latarnia (refs/kl_okrzei1a/street/map_1065874726086559.jpg) |

By day and in rain: the brick stays dark, the white block takes the low sun; the wet street is the city's own.

## 7. Detail level and budget

L2. An exception as in port_praski.md (one site, a whole district): the `port_praski` budget goes from 25000 to 26600 (24811 measured, 650 over before).

## 8. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| shaft | notched prism | 26.3 m | the tower's outline | M_STONE | dark brick |
| balconies | slabs and panes | seven floors | south-west corner | M_STONE, M_PANE | cut corner |
| crown | piers and beams | 3.7 m | tower top | M_STONE | open frame |
| block | prisms | eight storeys | the block's outline | M_STONE | white panels, orange walls |
| stacks | slabs and glass | six floors | court and ends | M_STONE | balconies |
| units | boxes | 26 | block roof | M_STONE | roof plant |
