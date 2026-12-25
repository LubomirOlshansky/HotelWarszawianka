# Piękna 49 (The Nest)

Site `the_nest`, ul. Piękna 49, 00-672 Warszawa, on the corner where Piękna leaves Koszykowa. Game x -937..-904.6, z 1233..1244.5; the long south front faces Koszykowa and Hala Koszyki, the narrow nose faces west, the north front faces Piękna. The street photo with the building's own name on the glass: refs/nest/streetview/sr3dVwRBthgce15snaanFw_h340.jpg.

## 1. Identity

Grupa 5 Architekci, 2018 ([Arch Showcase](https://www10.aeccafe.com/blogs/arch-showcase/2018/06/29/the-nest-in-warsaw-poland-by-grupa-5-architekci), [Arch2O](https://www.arch2o.com/the-nest-grupa-5-architekci), [Eurobuild](https://eurobuildcee.com/news/33868-gniazdo-na-rogu)).

1. A slim glass wedge whose west nose leans out over the pavement, higher up further out.
2. Three glass blocks stacked askew, a dark seam slab under the top one.
3. The dark shop floor set far back under the nose.
4. The open corner at the top of the nose: a slot of sky under a band of fins.
5. The grey stone stair core on the east end, taller than the glass, its blind wall one huge framed poster.

## 2. Massing

3D check: refs/nest/3dtiles/nest_top.png 2026-12-24

The tiles give the plan, the roof and the core; they flatten the lean. The lean, the steps and all heights come from crossing the sight lines of the same corner in two Street View panoramas (MBccWtcc h095 and XXrKre6X h045; the two heights of each corner agree within 0.4 m), moved 1.7 m south onto the mapped outline. Survey: python3 -I tools/massing_parts.py -960,1215,-885,1265.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Ground floor | Outline 32 × 10 m, 217 m² | Hidden under the glass; street photos show it 3 to 4 m behind the nose and under 1 m behind the long sides | fixed: own ring, 3.05 m to the soffit |
| Lower glass block | Not split on the map | Two office storeys, seam lines on both long sides | fixed: 3.05 to 10.4 m, nose from x -937.3 to -938.5 |
| Middle glass block | Not split on the map | Two storeys between the seams | fixed: 10.55 to 16.95 m, stands 0.3 to 0.5 m back at the nose, nose from x -938.0 to -938.9 |
| Top glass block | Height tag 27.4 m | Two storeys and a terrace storey, white rim, slatted glass roof on the nose | fixed: 17.35 to 27.8 m, nose from x -939.35 to -941.0 |
| Conservatory | Not mapped | Dark pointed glass volume on the west half of the roof | fixed: added, 2 m over the deck |
| Plant yard | Not mapped | Dark walled box with pale coolers west of the core | fixed: added, 28.6 m |
| Stair core | Not split on the map | Slab across the whole east end, over the roof line | fixed: 3 m deep, 29.3 m |
| Old houses on Koszykowa and Piękna | Separate outlines | 15 m and more away across both streets and the east yard | not ours: neighbours |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| south | Koszykowa, Hala Koszyki | 0 | refs/nest/streetview/sr3dVwRBthgce15snaanFw_h340.jpg | yes | about 23 narrow bays in three blocks: foot strip and two rows, two rows, three rows; shop panes, two pale upright boards, a steel canopy with cloth, six reed troughs, white building word low by the east end, stone slabs beyond the glass |
| west | the square | 270 | refs/nest/streetview/XXrKre6XTMOa4InXYhmcPQ_h045.jpg | yes | eight bays; deep pale fins on the lower and top blocks, flat glass on the middle one; dark seam slab; slot of sky and fin band at the top; three shop panes far back below |
| north | Piękna | 180 | refs/nest/streetview/8ZtJ4ks_YADBomLK86p6rA_h230.jpg | no | the same bays and rows; dark shop panes, patterned film, two pale boards, black steel doors by the core |
| east | the yard, Koszykowa from the east | 90 | refs/nest/streetview/pLGUwOOuznVBMcpyeGTNSw_h300.jpg | no | a black blind wall filled by one white-framed poster, grey slabs round the corner |

Koszykowa and Piękna: `kit_raked_curtain` with 23 even bays (`kit_rhythm` would be [1] × 23; the real panes are one 1.3 m module). Nose: 8 bays. The photo's small opening sashes are left out.

## 4. Roof

From refs/nest/3dtiles/nest_top.png: a white rim round a pale timber terrace, a slatted glass roof over the first 3 m of the nose, the dark pointed conservatory, the plant yard with one long pale cooler, the core's flat grey top.

## 5. Colour and material

Wall: mirror glass, its picture drawn pane by pane in steps of 0.8 m (`_nest_tone`): sky from #587a9c low to #3f6ea8 high with clouds #c6d3de; on Koszykowa the dark office beside Hala Koszyki (#1c282d) on the left and the green-grey one (#54706a) on the right, with the hall's own gable between them added by the race's street level; on Piękna the old houses (#8c7a60); on the nose the square's trees (#31463a). A greenish foot strip #2f443e. Accent: the dark seam and shop floor #2c3135 and #24272a. Frames: aluminium #8b9296 on the nose, the block edges and all of the lower block, #59656e on the long sides above it. Core: five blue slate greys from #4d555b to #768187. Panes are M_PANE; those that stay dark at night are closed shop glass (M_PAVILION + 0.96875), so their colour by day is ours; an office that lights up is matched to them by day (`kit_raked_curtain` with a `mirror`). The rest is M_STONE.

## 6. Ground

Black panels between shop panes; coarse check film for the hairdresser's houndstooth; boards read URODA and WŁOSY, the each shop pane shows a pale back wall, a counter and two lamps, the shop words are generic (the real names are left out). The word on the glass is GNIAZDO, 0.65 m high; shop words are about 0.3 m, each inside one pane, and the boards read upwards. Canopy 8.8 m long over the east half (16 to 24.8 m along the shop front), four posts with raking props. Six troughs 1.2 m long at 1.36 m pitch, from 15.5 to 23.5 m, stand at the canopy's edge (3.3 m out of the shop floor), clear of the mapped footway, the kerb and the Koszyki race's barrier. Solid: the set-back shop floor, the core, the leaning lower block with its underside, the troughs to 0.85 m.

## 7. Night and hours

Night check: no night photo (the saved Street View and Tiles are daylight only), family default

Family: office tower, screens and shop glass

Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | shop panes on all three street sides | warm | dusk to closing | _retail_glass with Use.RETAIL |
| flood | the KEBAB FM poster on the core, three lamp arms over its top edge | soft warm wash, darker than the shop windows | dusk to dawn | M_STONE + FLOOD_SOFT |
| letters | GNIAZDO on the Koszykowa glass | white | dusk to dawn | kit_letters in M_LAMP |

By day and in rain: the Koszykowa glass takes the low sun and the clouds; on a wet street the shop floor leaves one warm streak under the dark nose.

## 8. Detail level and budget

L2 (no night photo, so not L3), triangle budget 5600: a named exception to the L2 cap, because the start line of the street race looks straight at it. Estimate: 440 panes in about 750 pieces 1500, mullions and fins 800, stone 250, shops and words 700, terrace 300, roof 250, poster 300. Shots: tools/turntable.sh the_nest, tools/closeups.sh the_nest, the race camera (`--camview=7`) from x -1000, -975 and -940 on Koszykowa.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| blocks | kit_raked_curtain on three leaning rings | 30 × 6 to 11 m, tops 10.4, 16.95 and 27.8 m | over the shop floor | M_PANE, M_PAVILION closed, M_STONE frames | 1, 2 |
| seam | dark slab | 0.4 m | 16.95 to 17.35 m | M_STONE | 2 |
| corner | slot, fin band, slatted roof | 2.6 × 6 m, slot 1.5 m | top of the nose | M_STONE and M_PANE | 4 |
| shops | panes, kit_check_film, kit_proud_block boards, kit_letters | 3.05 m high | ground ring | M_PANE retail, M_STONE | 3 |
| terrace | canopy, posts, troughs with reeds | 8.8 × 3 m, 2.9 m high | Koszykowa, east half | M_STONE | 3 |
| core | prism with kit_slab_cladding | 3 × 9 m, 29.3 m | east end | M_STONE | 5 |
| poster | KEBAB FM: a spit before a setting sun | 7.7 × 24 m | east wall | M_STONE | 5 |
| roof | rim, deck, conservatory, plant yard | 27.0 m deck | roof | M_STONE, closed glass | 1 |
