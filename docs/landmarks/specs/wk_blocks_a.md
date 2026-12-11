# Bloki przy Wybrzeżu Kościuszkowskim (wk_blocks_a and wk_blocks_b)

Two unnamed OSM apartment rings across Skwer Cubryny from the Pawilon Tańca, background of the Pawilon promo reel (F, 2026-12-10). Site `wk_blocks_a` is ring 9739 (the three white blocks on the street), site `wk_blocks_b` is ring 2303 (the grey-beige courtyard block behind them).

## 1. Identity

- Three free-standing pale grey stone-panel blocks in a row on the street line, joined by lower links (refit 2026-12-11 from F's two Street View shots, refs/buw/f_photos/lipowa_corner_block_sv.png and lipowa1_along_wybrzeze_sv_2026.png).
- The NW block is the corner block across Lipowa from the University Library's ivy rotunda: its Lipowa gable has a dark glazed shop floor with louvre panels, and the street balconies wrap round onto it.
- Each block: a grey plinth floor with a dark glazed shop floor, four floors of dark brown recessed window bands with deep cantilevered pale slabs and full-width glass railings, the slabs stepping in and out from floor to floor, and a brown top floor set back from the street behind a glass terrace rail.
- Flat roofs with a thin white slab edge.
- Behind them the comb (wk_blocks_b, refit 2026-12-11 from 3D Tiles and Mapillary): a cream-white stone courtyard block, a long spine facing the Skwer and three tines pointing south-west, eight storeys (seven on the north-west end of the spine), floor-to-ceiling windows, glass balconies, a dark glazed ground floor, a flat roof with a low edge and plant boxes. Its Skwer face carries the same stepped glass balconies as the three blocks in front.

## 2. Massing

3D check: refs/wk_blocks_a/3dtiles/wk_blocks_a_top.png 2026-12-10; comb: refs/wk_blocks_b/3dtiles/wk_blocks_b_top.png 2026-12-11 (and h045, h135, h225)

Map: `python3 -I tools/massing_parts.py 100,-950,260,-760`; the two rings overlay the 3D top view exactly (checked by drawing them on it).

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| 9739 block SE (u 0 to 35) | one ring 101 x 113 m, h 20.8 m, street edge 130 m | white block 35 x 22 m, 5 floors plus dark set-back top floor | fixed: plinth 3.8 + 4 x 3.3 m, attic 17.0 to 20.3 m inset 1.5 m, slab to 20.8 m |
| 9739 block middle (u 52 to 82) | same ring | white block 30 x 22 m, same dress | fixed: same stack |
| 9739 block NW (u 99 to 134) | same ring | the corner block of F's photo 1 (Lipowa x Wybrzeże): grey block 35 x 23 m, slanted end, five floors and a set-back brown top floor | fixed: same stack; the Lipowa gable gets the shop floor and the wrapped balconies |
| 10285 at 103 to 158, -945 to -914 | one 14-corner ring 5.7 x 55 m, h 10.9 m (default) | the University Library's green glazed Lipowa wing, not a block (3D check: refs/lipowa1_corner/3dtiles/lipowa1_corner_top.png 2026-12-11) | not ours: BUW's, not the corner block |
| 9739 two links | notches 13 to 16 m deep | four-storey light links with small windows | fixed: prisms to 13.4 m |
| 2303 spine, SE part (0 to 62 m along the Skwer face) | one ring 89 x 146 m, h 24.1 m (LoD2) | long NE wing, eight storeys, stacked balcony bands (h225 count 8 rows), flat roof with plant boxes | fixed: 3.4 m ground floor + 7 x 2.95 m, top 24.1 m, 0.4 m slab edge |
| 2303 spine, NW end (62 m on, outer 23 m) | same ring | one storey lower than the SE part, the same balcony bands (h225 right of centre) | fixed: top 21.1 m, set 3 m under the SE part |
| 2303 three tines | same ring, three 8 to 23 m wings 14 to 55 m long to the SW | eight-storey wings with window grids, courtyards between (h135, top view) | fixed: same ring, top 24.1 m; the faces seen from the north-north-east take casements and balcony runs, the rest bare panes |
| 2302 at 106, -826 | 37 x 105 m, h 24.1 m | big block west of the comb | not ours: separate outline |
| 2301, 10285, 12843 | h 4 to 11 m | low sheds and houses | not ours: separate low buildings outside both rings |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| A street front | NE, Wybrzeże Kościuszkowskie | 135 | refs/buw/f_photos/lipowa1_along_wybrzeze_sv_2026.png | yes | per block a dark glazed shop floor, then four floors of dark brown window bands, glass-railed pale slabs 1.7 to 2.0 m deep stepping along the front (full, 0 to 72 %, 24 to 100 %, 0 to 80 % of the width; the middle block mirrored), a brown set-back top floor behind a glass terrace rail |
| A NW gable (Lipowa corner) | NW end | 225 | refs/buw/f_photos/lipowa_corner_block_sv.png | yes | grey stone gable with three columns of windows per floor, a dark glazed shop floor with louvre panels, the street balconies wrapping the corner on glass-railed white slabs, a brown set-back top floor |
| A SE gable | SE end | 45 | none (3D Tiles h225 only, a side seen from the Wybrzeże end) | no | pale gable with punched windows |
| A garden | SW | 315 | none (inner garden, no street sees it) | no | pale wall, bare panes |
| B NE spine (Skwer face) | NE | 135 | none (only the elevated 3D Tiles h225; no street sees it behind the blocks) | no | dark glazed ground floor, six floors of dark bands with pale glass-railed slabs stepping along the front, the eighth floor above the lower end, flat roof with a low edge |
| B tine ends | SW | 315 | refs/wk_blocks_b/street/map_479331169823874.jpg | no | cream-white stone, floor-to-ceiling windows in pairs, glass balconies on every other floor, a dark recessed glazed ground floor, stepped terrace on top |
| B tine sides, courts | NW, SE | 270 | refs/wk_blocks_b/street/map_155983686491413.jpg | no | the same cream stone with offset glass balconies, bare windows on the court faces |

Street photo: Mapillary 2020-07-10, CC-BY-SA (refs/wk_blocks_a/street/SOURCES.md). It shows the ground floor as a dark glazed shop floor, the balcony floors with pale glass railings and white slab edges, a lower stepped neighbour.

Street front: `kit_ribbon` per floor (frame brown `#4a3832`) with `kit_balcony_run` GLASS (rail `#9db4ae`, slab `#dad9d2`, runs offset per floor as above), `kit_balcony_run` GLASS depth 0.25 as the terrace rail at 17.0 m. The corner gable: `kit_shop_band`, `kit_bands` louvres, two wrapped `kit_balcony_run`. Not built: the black railing fence on the Lipowa side (a prop, not a kit part). Links: `kit_casements` 4 rows. Comb: spine face `kit_ribbon` ground floor and a `kit_ribbon` band plus `kit_balcony_run` GLASS per floor (offsets cycle along the face); the other faces seen from the north-north-east `kit_casements` with `kit_balcony_run` on floors 2, 4, 6, the rest `kit_panes`. Roofs: `_wk_a_roofs` and `_wk_scatter` (powisle3.gd) put the roof plant on the blocks, the links and the comb. Not built: the stepped top-floor terraces of the tine ends.

## 4. Roof

Read from refs/wk_blocks_a/3dtiles/wk_blocks_a_top.png, the h000 and h225 orbit views and refs/wk_blocks_b/3dtiles/wk_blocks_b_top.png (2026-12-11): flat grey membrane roofs under a pale 0.3 m coping; each of the three blocks carries a central skylight strip (three glazed lights, 0.7 m), a lift overrun and a stair house in pale render (3.6 x 3.0 m, 2.7 m, `#cfccc4`), a row of five air-conditioning units towards the street (1.8 x 1.3 x 1.0 m, `#c3c7ca`), pale plant boxes along the back (3.2 x 1.8 x 1.4 m), two vent pipes and a sedum patch; the second block is mirrored. The two links get a 0.3 m coping and a sedum green roof (`#788f55`, 0.2 m, inset 1.3 m; the h225 view shows planted terraces on them). The comb (wk_blocks_b) gets the same plant scattered on a 7 x 5.5 m grid along the spine axis, 1.8 m in from the coping, about 45 pieces on the 24.1 m and 21.1 m roofs (AC units, plant boxes, skylights, vent pipes, overruns, sedum patches; the tiles show the comb's roofs thick with plant). No solar panels are visible in the views, so none are built. Triangles: wk_blocks_a 2876 to 3416 (budget 3300 to 4100, measured +20 %), wk_blocks_b 3816 to 4096 (budget 4300 stays).

## 5. Colour and material

Wall `#bbbab2` (grey stone panels), accent `#dad9d2` slabs, brown bands and frames `#4a3832`, attic `#54423b`, roof `#6c7075`; comb wall `#d4d0c4` (cream-white stone, photos), slabs `#e8e6de`, frames `#454a50`, glass rails `#9db4ae`. All `M_STONE`.

## 6. Ground

Both stand on the pavement edge on the sloping embankment street; walls sink 0.9 to 1.2 m under the lowest ground.

## 7. Night and hours

Night check: no night photo (background housing, none found), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | - | - | - | windows only, lit by `kit_flat(6.0)` |

By day and in rain: grey blocks against the cream comb; the brown bands and pale slabs read as stripes.

## 8. Detail level and budget

L2 background (exception: two blocks and a 146 m comb on one frame, three storeys of detail per face). Budget wk_blocks_a 4100 triangles (measured 2876 after the facade refit, 3416 with the roof plant), wk_blocks_b 4300 (measured 3571 before the refit, 3816 after, +7 %; the budget stays).

```sh
python3 -I tools/facade_budget.py ribbon:15:10 balcony_run:12 casement:60 panes:40 --base=500 --budget=4100
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| blocks | three prisms, `kit_ribbon` and `kit_balcony_run` GLASS | 31 to 35 x 22 m, 20.8 m | on the street line | M_STONE | brown bands, offset slabs |
| attic | inset prisms | 3.3 m, inset 1.5 m | on each block | M_STONE | dark top floor |
| links | two prisms, `kit_casements` | 17 x 13 m, 13.4 m | between blocks | M_STONE | lower links |
| comb | ring prism to 21.1 m plus clipped prisms to 24.1 m, `kit_ribbon`, `kit_balcony_run`, `kit_casements`, `kit_panes` | 89 x 146 m, 21.1 and 24.1 m | rear of the street blocks | M_STONE | cream stone, stepped glass balconies |

## 10. SYRENKA, the ice-cream café (F, v4 pin 4, 2026-12-11)

A parody ice-cream café in the NW block's ground floor on the Wybrzeże front (`_wk_a_lodziarnia`, u 104.6 to 119.0 of the front): lit shop windows (`kit_shop_band`), a serving hatch with a shelf, a door, a pink fascia with the neon name SYRENKA (neon_signs.gd LANDMARK_WORDS), a pink and cream striped awning 1.5 m out, a menu board ("LODY", three scoops) and three pavement tables with two chairs each, every one on its own ground sample. The dark ground ribbon of the block stops either side of it. Its queue (crowds.gd `wk_syrenka`, up to 10 people along the front under the awning, summer evenings fullest) is the existing gated trend queue. Triangles: wk_blocks_a 3840 (budget 4100 holds).
