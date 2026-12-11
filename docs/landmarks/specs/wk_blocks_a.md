# Bloki przy Wybrzeżu Kościuszkowskim (wk_blocks_a and wk_blocks_b)

Two unnamed OSM apartment rings across Skwer Cubryny from the Pawilon Tańca, background of the Pawilon promo reel (F, 2026-12-10). Site `wk_blocks_a` is ring 9739 (the three white blocks on the street), site `wk_blocks_b` is ring 2303 (the grey-beige courtyard block behind them).

## 1. Identity

- Three free-standing white blocks in a row on the street line, joined by lower links.
- Each block: a white plinth floor, four floors of dark recessed balcony bands between thin white slabs with pale glass railings, and a dark top floor set back from the street.
- Flat roofs with a thin white slab edge.
- Behind them a taller comb-shaped grey-beige block of seven storeys with tall window rows and a parapet.

## 2. Massing

3D check: refs/wk_blocks_a/3dtiles/wk_blocks_a_top.png 2026-12-10

Map: `python3 -I tools/massing_parts.py 100,-950,260,-760`; the two rings overlay the 3D top view exactly (checked by drawing them on it).

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| 9739 block SE (u 0 to 35) | one ring 101 x 113 m, h 20.8 m, street edge 130 m | white block 35 x 22 m, 5 floors plus dark set-back top floor | fixed: plinth 3.8 + 4 x 3.3 m, attic 17.0 to 20.3 m inset 1.5 m, slab to 20.8 m |
| 9739 block middle (u 52 to 82) | same ring | white block 30 x 22 m, same dress | fixed: same stack |
| 9739 block NW (u 99 to 134) | same ring | white block 35 x 23 m, slanted end | fixed: same stack |
| 9739 two links | notches 13 to 16 m deep | four-storey light links with small windows | fixed: prisms to 13.4 m |
| 2303 comb | ring 89 x 146 m, h 24.1 m | seven-storey long NE wing and three SW tines, flat roof with parapet | fixed: one prism to 23.0 m with a 0.45 m parapet |
| 2302 at 106, -826 | 37 x 105 m, h 24.1 m | big block west of the comb | not ours: separate outline |
| 2301, 10285, 12843 | h 4 to 11 m | low sheds and houses | not ours: separate low buildings outside both rings |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| A street front | NE, Wybrzeże Kościuszkowskie | 135 | refs/wk_blocks_a/photos/wk_street_1.jpg | yes | per block a dark glazed shop floor, then four floors of full-width glass-railed balcony bands over thin pale slabs, a set-back top floor |
| A NW gable | NW end | 225 | refs/wk_blocks_a/photos/wk_street_1.jpg | yes | pale gable with three columns of punched windows per floor, balcony band wrapping the corner |
| A SE gable | SE end | 45 | none (3D Tiles h225 only, a side seen from the Wybrzeże end) | no | pale gable with punched windows |
| A garden | SW | 315 | none (inner garden, no street sees it) | no | pale wall, bare panes |
| B NE wing | NE | 135 | none (back street, only 3D Tiles h090) | no | seven rows of tall windows at about 3.4 m, long unbroken wing |
| B rest | W, S, courts | 270 | none (courtyards, only 3D Tiles h225) | no | bare window panes in a regular grid, flat roof |

Street photo: Mapillary 2020-07-10, CC-BY-SA (refs/wk_blocks_a/street/SOURCES.md). It shows the ground floor as a dark glazed shop floor, the balcony floors with pale glass railings and white slab edges, a lower stepped neighbour.

Street front: `kit_ribbon` per floor (frame `#33383d`) with `kit_balcony_run` GLASS (rail `#9fb3bd`, slab `#ecece8`). Links: `kit_casements` 4 rows. Comb: `kit_casements` on the faces to the street and north-west, `kit_panes` elsewhere.

## 4. Roof

Read from refs/wk_blocks_a/3dtiles/wk_blocks_a_top.png: flat dark grey roofs with plant boxes, white slab edge, links with grey roofs. Plant boxes are left for the detail pass.

## 5. Colour and material

Wall `#dcdcd6` (blocks), accent `#ecece8` slabs, frames `#33383d`, attic `#464c53`, roof `#6c7075`; comb wall `#c4beb0`, frames `#3d3f43`. All `M_STONE`.

## 6. Ground

Both stand on the pavement edge on the sloping embankment street; walls sink 0.9 to 1.2 m under the lowest ground.

## 7. Night and hours

Night check: no night photo (background housing, none found), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | - | - | - | windows only, lit by `kit_flat(6.0)` |

By day and in rain: white blocks against the darker comb; the dark balcony bands read as stripes.

## 8. Detail level and budget

L2 background (exception: two blocks and a 146 m comb on one frame, three storeys of detail per face). Budget wk_blocks_a 3300 triangles (measured 2766, +20 %), wk_blocks_b 4300 (measured 3571, +20 %).

```sh
python3 -I tools/facade_budget.py ribbon:15:10 balcony_run:12 casement:60 panes:40 --base=500 --budget=3300
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| blocks | three prisms, `kit_ribbon` and `kit_balcony_run` GLASS | 31 to 35 x 22 m, 20.8 m | on the street line | M_STONE | balcony bands |
| attic | inset prisms | 3.3 m, inset 1.5 m | on each block | M_STONE | dark top floor |
| links | two prisms, `kit_casements` | 17 x 13 m, 13.4 m | between blocks | M_STONE | lower links |
| comb | one prism, `kit_casements` and `kit_panes` | 89 x 146 m, 23 m | rear of the street blocks | M_STONE | grey-beige block |
