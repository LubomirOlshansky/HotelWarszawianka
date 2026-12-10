# Brama główna warszawskiego ZOO

## 1. Identity

The entrance at Ratuszowa 1/3 has two low timber ticket pavilions under broad terracotta hips. Pale masonry piers frame their covered passages. A dark, roofless metal gate sits between them, and a run of stone piers with iron infill follows the pavement east. The zoo records the bent-metal zebra gate as a design from the 1980s. The model uses plain place lettering `ZOO` across the top of the west gate leaf. [Warsaw Zoo gate history](https://zoo.waw.pl/o-nas/95-lecie-warszawskiego-zoo/brama)

## 2. Massing

The two unnamed retail outlines straddle the forecourt at approximately (−18, −2254) and (−3, −2264). The named `ZOO` outbuilding at (209, −2587) lies well inside the grounds. Use (−10.1, −2258.4) as the local origin and run the frontage east-northeast along (0.815, −0.580), with positive depth toward the street. Use the two mapped outlines to replace their LoD2 runs and OSM shells. The smaller timber rooms sit behind the roof edges. Both are single-storey service buildings. The approximately 3 m eave heights follow the street photo proportions, while the LoD2 roof levels corroborate the heights of the ridges.

3D check: refs/zoo_brama/3dtiles/zoo_brama_top.png 2026-12-04

Surveyed with `python3 -I tools/massing_parts.py -75,-2320,53,-2190 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| West pavilion at −18, −2254 | Unnamed 82 m² retail outline, `h` 4.3 m. LoD2 roof at 5–6 m | One ground storey in a dark timber room under a near-square, four-sided terracotta hip. A deep overhang covers the passage at the gate end | fixed: 10.3 × 8.3 m eaves at 3.0 m, 4.9 m ridge, recessed room and free-standing pale piers |
| East pavilion at −3, −2264 | Unnamed 103 m² retail outline, `h` 4.3 m. LoD2 roof band at 5 m | One storey, wider along the street than the west booth, with a longer terracotta ridge and deep overhangs. Its southeast eave is a little closer to the street | fixed: 12.9 × 8.4 m eaves at 3.15 m, 5.15 m ridge, room set back between the two side passages |
| Central gate | The service approach runs between the outlines. One short dark fence segment meets the east booth | The two roofs stay separate over the street-to-allée gap. The low iron leaves are clear in street references and weak in the aerial mesh | fixed: roofless gate, dark 1.9 m frames across the unmapped span and a join to the short mapped section |
| East perimeter starter | Fence bends from the east booth to its Ratuszowa alignment, then continues east. No plinth or pier volumes are tagged | The line is in deep tree shade on top. Street level shows pale piers and a low base along the first iron bays | fixed: a 13 m plinth and pale piers along that first straight run, with the mapped fence providing infill |
| Kondory at 32, −2320 | Named aviary, `h` 14 m, OSM only | Deep inside the tree canopy at the survey's north edge. No clear height read from the roof crop | not ours: the aviary inside the zoo |
| Part at 7, −2312 | Small 39 m² outbuilding, `h` 4.3 m, OSM only | Ground by the inner path and enclosures, largely hidden by trees | not ours: interior outbuilding |
| Part at −42, −2229 | 32 m² outbuilding, `h` 4.3 m, scant LoD2 | Small terracotta hip near the end of the grey-roof administration wing | not ours: separate structure west of the entrance fence |
| Part at −52, −2230 | 26 m² outbuilding, `h` 4.3 m, LoD2 | Low form at the administration wing, hard to pick out under the trees | not ours: administration-side outbuilding |
| Part at −9, −2213 | 63 m² retail outline, `h` 4.3 m, OSM only | Low roof at the back of the commercial group across the road | not ours: opposite-side retail |
| Part at 1, −2221 | 163 m² retail outline, `h` 4.3 m, broad 4 m LoD2 roof | The opposite retail row reads as a grey deck with red-roofed extensions | not ours: opposite-side retail |
| Part at 24, −2234 | 83 m² retail outline, `h` 4.3 m, OSM only | Lower reddish roof in the separate group east of the grey deck, on the south side of Ratuszowa | not ours: opposite-side retail |
| Part at 32, −2241 | 56 m² retail outline, `h` 4.3 m, OSM only | Red roof in the roadside group across Ratuszowa, partly under trees | not ours: opposite-side retail |
| Part at 36, −2238 | 11 m² outline, `h` 4.3 m, OSM only | Very small extension at the same opposite-side group, partly obscured | not ours: opposite-side annex |
| Administration wing | 7.6 m office outline centred at −77, −2223, just west of the survey box | Long grey flat roof and pale frontage at the west edge of the obliques | not ours: administration offices beyond the first fence stretch |

## 3. Facade

The May 2026 Mapillary front and June 2026 Street View show one ground level on each pavilion. The west booth has four narrow glazed openings, a wider end opening and a gate-side open passage. Use `kit_rhythm` from west to east with `[1, 1, 1, 1, 1.35, -1.65]` and a `kit_shopfront` for the wider end opening. The east roof shelters a passage, a bank of three ticket bays, and an outer return passage. Use `[-1.65, 1, 1.1, 1, -1.35]` with a narrow glazed entrance at the outer edge of the timber room. The negative entries reserve open space under the hips. Use dark-framed casements with simple mullions for the ticket and inner return windows and simple panes on the rear. Add `kit_shade` under both eaves and two board joints below the sills.

On the gate, group the dark rails and vertical bars together in the site's shared building material. Place the three plain `ZOO` letters on a dark panel tied into the upper rail of the west leaf. Keep the gate top at pedestrian height so the allée and sky read through. The first three eastern perimeter bays carry open ironwork above the mapped infill, between pale piers on a low plinth. [May 2026 street reference](https://www.mapillary.com/app/?pKey=1567766548287437)

## 4. Roof

`refs/zoo_brama/3dtiles/zoo_brama_top.png` shows two terracotta hips with wide overhangs. The west ridge is short, and the wider east roof has a distinctly longer ridge parallel to the street. The street photos show small flues above the hips. Allow two small `kit_chimney` stacks in the detail pass.

## 5. Colour and material

The wall colour is red-brown timber `#56382e`, the accent is warm grey stone `#a99b84`, and the frames are dark brown-grey `#272623`. Use a weathered terracotta roof, `#a36c54` on the west and `#a2614f` on the east. Roof undersides and fascia read as deep warm brown. The gate and fence iron read as charcoal `#303531`. Use `M_STONE` for these solid colours, `M_PANE` for ticket and service glazing, and `M_LAMP` for the small lamp faces.

## 6. Ground

The pavilion eaves stand roughly 8 m behind the near curb of Ratuszowa, across the pedestrian forecourt. Collide the solid rooms and the roof-support piers. Keep the paved approach and side passages clear. The main gate rails sit within the entrance line. On the east, the low plinth follows the bend in the mapped perimeter fence. The city supplies the mapped fence infill, the outer fence, road, pavement, crosswalk and street furniture.

## 7. Night and hours

Night check: no night photo (searches for the Ratuszowa gate and night zoo events yielded daylight entrance views and photographs from inside the zoo), family default

Family: screens and shop glass

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| edges | small under-eave lamps at the forecourt and passage sides of both pavilions | warm neutral | dusk to dawn | short `kit_edge_line` strips in `M_LAMP` |
| lobby | east pavilion's public-facing ticket and entrance glass | warm cream | staffed dusk and early evening, dark late | `kit_lobby` with `closes = true` |
| screen | short status display above the east ticket windows | subdued amber | staffed hours only | scheduled emissive strip, awaiting a kit part |

The zoo opens at 09:00 and seasonal closing ranges from 16:00 to 19:00. The ticket offices close an hour earlier. The lamps provide the modeled night cue. The gate lettering is painted and reads in reflected light. [Warsaw Zoo opening hours](https://zoo.waw.pl/wizyta-w-zoo/godziny-otwarcia)

By day and in rain: Late sun warms the west hip and pale pier faces. Wet paving catches small warm highlights from the two eaves, with the dark iron and dark ticket glass between them after closing.

## 8. Detail level and budget

L2 triangle budget 560. The pre-build estimate is 507 triangles. The base allowance includes the pavilion and gate volumes, the perimeter starter, and metalwork, lettering and light strips for the detail pass.

```sh
python3 -I tools/facade_budget.py casement_dressed:8 shopfront:5 shade:7 panes:4 chimney:2 --base=315 --budget=560
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| west booth | recessed rectangular room and roof-support piers | 10 × 8 m under the eaves | west of the main opening | M_STONE timber and stone | Shorter pavilion with a gate-side passage |
| east booth | wider rectangular room and roof-support piers | 12.5 × 8.4 m under the eaves | east of the main opening | M_STONE timber and stone | Larger ticket front with passages at the ends |
| roofs | two hips, broad eaves and small flues | about 5 m to the ridges | pavilion tops | M_STONE terracotta | Two separate roofs with different ridge lengths |
| gate | two slim iron leaves and a painted plaque | about 7 m wide and 1.9 m high | between the pavilions | M_STONE charcoal and pale paint | Open-air gate with plain ZOO lettering |
| perimeter | low plinth, pale piers and a two-sided rail and bars | first 13 m east of the pavilion | begins beyond the eastern eave and follows the pavement | M_STONE stone and iron | Street boundary ties back to the city fence |
| ticket fronts | grouped shopfronts, casements and under-eave shade | one low storey | Ratuszowa fronts and short returns | M_PANE and M_STONE | Narrow ticket bays alternate with wider passage openings |
| lighting | short lamp strips and closing lobby glazing | small lamp faces and one lobby bay | under the eaves and on the east front | M_LAMP and M_PANE | Warm entrance cue after dusk |
