# Praga I along Jagiellońska 42–46

## 1. Identity

A pale narrow tower at no. 42, the unusually long slab at no. 44, two smaller rear slabs at 44A and 44B, and the lower salmon end at no. 46 make the east street wall. Park greenery and the tram curve leave the west side open. [Heritage register](https://commons.wikimedia.org/wiki/File:Rejestr_zabytk%C3%B3w_2023-06-30_PL_MAZ-WAR.pdf)

## 2. Massing

Use the five named-by-address rings in their separated positions. Preserve the shallow kinks and expanded ends of no. 44 and the tower’s offset core. Rear blocks with entrances on the parallel streets remain their own volumes in the city.

3D check: refs/jagiellonska_north/3dtiles/jagiellonska_north_top.png 2026-12-04

Survey with `python3 -I tools/massing_parts.py 382,-2518,550,-2307 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Jagiellońska 42 tower shaft | 292 m², 24 × 16 m, h 40.6 m. LoD2 36 and 37 m | Eleven to twelve level lines read across the blank and balcony sides. Pale slab with a dark roof and stepped profile | fixed: 36.8 m body |
| Jagiellońska 42 roof house | LoD2 high band 40 m over 37 m² | White lift house sits back from street and side edges | match: 40.2 m total, with grey cap |
| part at 546, -2408 | h 24.1 m (LoD2), 7 corners, 63 x 11 m, 706 m2 | Taller cross slab in next street line | not ours: beyond the back ranges |
| Jagiellońska 44 | 136 × 11 m, h 14.2 m, LoD2 15 m | Long four-level sand-coloured slab with a black-grey deck, pale edge and regular small plant boxes | match: 14.8 m weathered deck |
| Jagiellońska 44B | 339 m², h 14.2 m, LoD2 14 m | Four rows with a short dark roof and scattered vents | match: 14.0 m |
| part at 486, -2479 | h 14.2 m (LoD2), 18 corners, 60 x 41 m, 1334 m2 | C-shaped block enclosing a further court | not ours: separate housing behind no. 46 |
| Jagiellońska 44A | 337 m², h 14.2 m, LoD2 14 m | Four rows on the same orientation as 44B. Dark flat roof | match: 14.0 m |
| part at 513, -2429 | h 14.2 m (LoD2), 7 corners, 67 x 10 m, 656 m2 | Cross slab behind 44B | not ours: further from frontage |
| part at 534, -2512 | h 14.2 m (LoD2), 9 corners, 24 x 12 m, 279 m2 | Far rear range beyond no. 46 | not ours: off Ratuszowa |
| Jagiellońska 46 | 367 m², 48 × 11 m, h 10.9 m, LoD2 11 m | Three levels on warm salmon plaster and a dark flat lid | match: 10.7 m |
| part at 432, -2498 | h 7.6 m (LoD2), 4 corners, 31 x 12 m, 374 m2 | Separate flat bar farther back from corner no. 46 | not ours: Ratuszowa yard frontage |
| part at 445, -2488 | h 4.3 m (OSM tag only), 4 corners, 3 x 2 m, 7 m2 | Small detached yard feature | not ours: open courtyard |
| part at 446, -2472 | h 4.3 m (LoD2), 16 corners, 11 x 8 m, 81 m2 | Small low detached building | not ours: court fixture |
| part at 512, -2337 | h 4.3 m (OSM tag only), 4 corners, 6 x 3 m, 20 m2 | Tiny ground outline between slab and tower | not ours: isolated utility |
| part at 526, -2363 | h 4.3 m (LoD2), 20 corners, 12 x 25 m, 299 m2 | Shallow grey flat roof behind no. 44 | not ours: freestanding utility |
| part at 537, -2473 | h 4.3 m (OSM tag only), 4 corners, 4 x 4 m, 15 m2 | Small yard fixture | not ours: beyond the rear range |

## 3. Facade

No. 44 repeats apartment modules along the road. From the northwest end use four groups of `[1.25, 1, 1, -0.55, 1, 1.25, 1, 1]` with the joints and entrances aligned to the wider stair sections. No. 46 uses `[1, 1.25, 1, -0.6, 1, 1, 1.25, 1, -0.6, 1, 1.25, 1, 1]`. The tower’s road face reads `[1.25, 1.25, -0.65, 1]`, with pale rail stacks along the narrow near return. Rear 44A and 44B have short runs of paired openings and a stair break `[1, 1, 1.2, -0.6, 1.2, 1, 1]`. Where tree cover hides a module, use the spacing of adjacent visible repeats. Use lean casements with `Bars.MULLION`, panel joints, loggia stacks and one lightweight stair strip per entrance.

## 4. Roof

Dark slate-grey membrane on the four low slabs, with the long deck of no. 44 continuous across the shallow turns. The pale tower roof has a white recessed block. The top views show rows of small vents and a few low cores. Match the tall-vs-long silhouette before small plant.

## 5. Colour and material

Tower wall `#d5d5d0`, wall at 44 `#c1b8a3`, 44A and 44B `#c5bdad`, 46 muted pink `#bd9a87`. Accent `#7e7973`, window frames `#edece2`, roof asphalt `#5f636c`. Use M_STONE and M_PANE.

## 6. Ground

Keep the grass setback by the tram, grass between the independent rear ranges and the footpath at no. 46. Collision follows each shell separately.

## 7. Night and hours

Night check: no night photo (the available estate panoramas were daytime), family default

Family: residential grid

Profile: panel_estate

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| stairwells | entrance axes over no. 44 and beside the tower’s service core | warm white | all night | kit_stair_strip and a warm kit_crown_band landing |

By day and in rain: Low sun picks out the west face of the long slab. In rain scattered warm flat lights and the stair strips skim the near footpath.

## 8. Detail level and budget

L2 triangle budget 4150. The pre-build estimate is 3722 triangles, including all massing and the proposed facade pass. A block-size exception covers the separate properties in this stretch. Phase 1 uses the top and orbit comparisons. Phase 2 uses the day, dusk, night and late-night closeups.

```sh
python3 -I tools/facade_budget.py casement:298 panes:155 loggia:72 joints:1:35 stair_strip:7:4 shade:20 canopy:6 --base=640 --budget=4150
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| tower | stepped prism and inset lift house | 24 × 16 m, 40.2 m high | no. 42 | M_STONE pale concrete | tall profile |
| slab | long narrow flat prism | 136 × 11 m, 14.8 m high | no. 44 | M_STONE pale plaster | continuous street bar |
| returns | three separate flat prisms | 29 m each at 44A/B, 48 m at 46 | rear court and Ratuszowa end | M_STONE pastel plaster | open spaces of Praga I |
| faces | kit_casements, kit_joints and kit_loggia | three to twelve levels | street wall and returned ends | M_STONE and M_PANE | estate bay grouping |
