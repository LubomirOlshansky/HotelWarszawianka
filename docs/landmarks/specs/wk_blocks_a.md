# Wybrzeże Kościuszkowskie 45 and Leszczyńska 4 (wk_blocks_a and wk_blocks_b)

The two blocks of flats across Leszczyńska from Elektrownia Powiśle and the private garden lane between them.
Site `wk_blocks_a` is OSM ring 9739, `wk_blocks_b` ring 2303. Rebuilt from zero on 2026-12-23 for the helicopter
reel's last frame (F: "identify the two houses that show a little, and model them") in
`game/scripts/landmarks/leszczynska.gd`; until then they were background blocks of the Pawilon reel.

## 1. Identity

- **Wybrzeże Kościuszkowskie 45**: three long pavilions, each a stack of full-length pale balconies with glass rails before wine-red walls, a planted roof terrace behind a wide pale metal rim, joined by low grey brick links with roof gardens; dark shops on the river street, a stone front with the garage on Leszczyńska.
- **Leszczyńska 4**: pale limestone round a long court, French windows, small glass balconies out of step from floor to floor, one dark storey set back behind a glass rail with two flush storeys over it, a tall gateway under loggias.
- **The lane**: setts, clipped round trees, yellow-green box, a long planted box, an oval lawn with two round beds, a gate on Leszczyńska.

## 2. Massing

3D check: refs/heli_houses/3dtiles/heli_houses_top.png 2026-12-23 (and h000 to h315, and the reel camera's own view refs/heli_last/3dtiles/heli_last_frame.png)

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| 45, south pavilion | one ring for the whole row | 35 x 23 m, slanted along Leszczyńska, five storeys of flats over shops, 24 m | fixed |
| 45, middle pavilion | same ring | 30 x 23 m | fixed |
| 45, north pavilion | same ring | 34 x 23 m, slanted along Lipowa | fixed |
| 45, two links | same ring | 17 x 12.5 m, 13 m, gardens on top, rooms that hang out over them | fixed |
| 4, south part round the court | one ring, 24.1 m | 88 x 58 m, 25 m | fixed |
| 4, link on the lane | same ring | 14 m long, 19 m, a planted terrace | fixed |
| 4, north part | same ring | 56 m along the lane, 25 m | fixed |
| 2301, 2302, 10285, 12843 | separate outlines | neighbours | not ours: their own outlines |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| 45, lane side | SW | 315 | refs/leszczynska_w/street/map_920880815418467.jpg | yes | five rows of full balconies, wine-red walls, stone cross-walls, planted terrace |
| 45, Leszczyńska | SE | 45 | refs/leszczynska_e/street/map_121687349965609.jpg | yes | stone ground floor with the garage and the name, stone and wine-red storeys in turn |
| 45, river street | NE | 135 | refs/leszczynska_e/street/map_1054685168393727.jpg | yes | dark stone shops under the same balconies |
| 4, Leszczyńska | SE | 45 | refs/leszczynska_w/street/map_479331169823874.jpg | yes | French windows, the dark storey, the gateway under loggias |
| 4, lane side | NE | 135 | refs/leszczynska_w/street/map_555359958800255.jpg | yes | the same with glass balconies out of step |
| 4, court sides | SW, NW | 225 | none (a closed court, seen in the 3D view only) | no | the same windows, fewer balconies |

Street photos: Mapillary (CC-BY-SA, SOURCES.md in each folder) and Street View of June and September 2026, reference only.

## 4. Roof

45: a wide pale metal rim falls to a sunk grey deck with a long rooflight, vents and boxes; the top flats' terrace
carries troughs of shrubs. 4: a pale felt roof with seams behind a white double edge, about forty dark vents and boxes.

## 5. Colour and material

45: stone `#d9d5cb`, slabs `#e2dfd7`, walls `#8c2f33`, links `#8b8278`, rim `#c9cdd0`. 4: stone `#d6d3cb`, dark storey
`#6b6059`, roof `#b9c6cd`. Glass rails `#7fb3bd`. All `M_STONE` and the kit's window panes.

## 6. Ground

Walls sink 0.8 m under the lowest ground. The lane's setts and slabs are draped over the map's; its two service
lanes carry the same tone from `tools/heli_reel_ground.py`.

## 7. Night and hours

Night check: no night photo (background housing, none found), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | the shops on the river street, the gateway's lamp | warm | shop hours, all night | `kit_shop_band`, M_LAMP |

By day and in rain: the low sun lights the pale rims and balcony edges; the wine-red walls stay in shade behind glass.

## 8. Detail level and budget

L2, triangle budget 15200 for wk_blocks_a (14462 built) and 15300 for wk_blocks_b (14536 built; exception: two
city blocks of 130 m with a lived-in window for every flat, in a reel's last frame).

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| pavilions | prisms, slabs, rails | 30 to 35 x 23 x 24 m | river street | M_STONE | balcony stacks |
| links | prisms with gardens | 17 x 12.5 x 13 m | between them | M_STONE | roof gardens |
| boxes | hung rooms | 3.4 x 6 x 4.6 m | over the links | M_STONE | pale stone |
| court block | three rings | 25 m, 19 m, 25 m | behind the lane | M_STONE | dark storey, balconies out of step |
| gateway | passage, loggias | 10.8 x 6.4 m | Leszczyńska | M_STONE | tall dark gate |
| lane | drapes, beds, trees, lawn | 130 m | between the houses | M_STONE | garden |

## 10. SYRENKA, the ice-cream café (F, v4 pin 4, 2026-12-11)

A parody ice-cream café in the north pavilion's ground floor on the Wybrzeże front (`_wk_a_lodziarnia`, u 104.6 to 119.0 of the front): lit shop windows (`kit_shop_band`), a serving hatch with a shelf, a door, a pink fascia with the neon name SYRENKA (neon_signs.gd LANDMARK_WORDS), a pink and cream striped awning 1.5 m out, a menu board ("LODY", three scoops) and three pavement tables with two chairs each, every one on its own ground sample. The dark ground ribbon of the block stops either side of it. Its queue (crowds.gd `wk_syrenka`, up to 10 people along the front under the awning, summer evenings fullest) is the existing gated trend queue. 
