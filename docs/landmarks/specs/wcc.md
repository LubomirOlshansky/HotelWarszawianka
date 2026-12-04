# Warsaw Corporate Centre

## 1. Identity

The 1993 office at Emilii Plater 28 has five sandy punched-window rows over a dark two-level base, a tall glazed corner on Nowogrodzka and three dark upper storeys that step back from the streets. A pale service core meets the roof near its north edge. [ARCHIwum Warszawy lat 90.](https://archiwumlat90.pl/obiekty/obiekt/?id=341&source=table) · [Office brochure](https://www.officefinder.pl/pp-warsaw-corporate-center/Warsaw%20Corporate%20Center.pdf#page=1)

## 2. Massing

Use the 32 × 32 m named outline at `(-1212, 696)`, with its southwest corner on the junction. Local u runs east from `(-1235.9, 685.3)`, v runs south. The gaps in the 3D mesh west of Emilii Plater are outside the outline.

3D check: refs/wcc/3dtiles/wcc_top.png 2026-12-01

The reference manifest dates the captures to December 4. Map query: `python3 -I tools/massing_parts.py -1268,638,-1163,743 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| WCC main shaft and base | 990 m², 9 corners, h 34 m, LoD2 run 5604 | Street section has two dark levels and five sandy office rows, about 26 m at 3.7 m per level. The southwest glass corner reads as its own vertical bay | fixed: 7.4 m base and 25.9 m shaft with a narrow dark corner |
| Lower glazed tier | Included in outline | One glazed floor above the stone, with a lip above the punched rows and a deeper setback at the corner | fixed: first dark band from 25.9 to 29.6 m |
| Middle glazed tier | LoD2 lower roof bands at 31 and 34 m | Second dark floor with silver roof edges, stepped in from the south and west | fixed: second band from 29.6 to 33.3 m |
| Upper glazed tier | LoD2 roof band at about 38 m | Third dark floor set back to a flat grey cap. The steps follow the two street faces | fixed: third band from 33.3 to 37.0 m |
| North core and rooftop services | LoD2 roof band at about 41 m | Pale rear service core, two grouped rooftop boxes and central flat plant patch | fixed: core to 40.8 m and grouped equipment on flat slate roof |
| East adjoining slab at −1186, 693 | 410 m², h 30.7 m, LoD2 26–28 m | Pale flats and balconies with a shallow dark roof on Nowogrodzka | not ours: separate residential slab |
| Northeast rear range at −1179, 651 | 405 m², h 17.5 m, LoD2 about 20 m | Pale long range set back across the tree court | not ours: separate rear range |
| Northwest courtyard house at −1217, 665 | 695 m², h 17.5 m, LoD2 mostly 23 m | Lower pitched zinc roof and brick courtyard façades behind WCC | not ours: independent courtyard house |
| North low part at −1194, 646 | 119 m², h 4.3 m, LoD2 about 4 m | Low infill behind the northeast range | not ours: rear context |
| Rear low part at −1200, 680 | 179 m², h 4.3 m, LoD2 about 5 m | Narrow lean-to between the adjacent courtyard house and WCC | not ours: preserve the low yard structure |
| Across Nowogrodzka | LoD2 run 5609 near −1167, 739 | Separate low block visible at lower right of the top | not ours: across the road |

## 3. Facade

Nowogrodzka and Emilii Plater show nine punched openings per floor, each in three narrow–wide–narrow groups. The close reads of h315 and face071 show which of the openings have mullions. Use `kit_rhythm` weights `[1, 1.43, 1, 1, 1.43, 1, 1, 1.43, 1]` on Nowogrodzka and `[1, 1.35, 1, 1, 1.35, 1, 1, 1.35, 1]` on Emilii Plater. The corner curtain occupies three separate planes. The first floor above the shop base repeats the nine openings with a larger frame. Five shop bays face each street and the lit lobby turns the corner. The three crown tiers have tighter mullions on the street than on the back and court sides, with a gap for the north service spine. The rear gets 48 plain panes. Use `kit_night("office_rows", 37.0)` and `kit_flat(0.0)`. The 2026 Mapillary photos under `refs/wcc/photos/` show the corner and two-level base.

## 4. Roof

The top and h315 views show three near-square stepped perimeters, flat slate top and pale edge lines. A broad box occupies the middle-north roof. The pale rear core rises into the north pair of mechanical masses. Group the visible equipment into three box silhouettes. The open treed court to the east stays clear.

## 5. Colour and material

Warm sandy limestone wall `#c3ac8e`, dark blue-grey accent `#3f4d5a`, silver-grey mullion `#a0aeb2`. Use shared `M_STONE` for the massing, with broad roof slate `#646a70` and the core in pale grey stone. Use shared panes for the later dark glazing.

## 6. Ground

Keep shop glass and the lobby in the dark base above the two existing sidewalks. Give the corner a continuous glass return. Use “BIURA PLATER” if an entrance wordmark is needed.

## 7. Night and hours

Night check: no night photo (address and office name searches produced daylight photos and views of the Warsaw Financial Center), family default

Family: office tower, screens and shop glass

Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | at the Emilii Plater and Nowogrodzka junction | soft ivory | all night | kit_lobby |

By day and in rain: low sun picks out the western sandstone and the glazing mirrors the cooler sky. At night the corner lobby and the remaining office rows reflect on the wet junction. The lobby reads brighter than the office windows. The roof is below the aviation-light threshold.

## 8. Detail level and budget

L2, triangle budget 2100. `facade_budget.py casement:72 casement_dressed:36 panes:48 curtain:2:29 curtain:1:8 curtain:6:35 curtain:6:11 curtain:3:23 shopfront:10 shade:17 --base=145 --budget=2100` estimates 2097 triangles. The remainder covers roof plant and the lobby. Review the stepped silhouette and roof before the facade and four lighting rows.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| dark_base | prism | 32 × 31 × 7.4 m | street level | M_STONE | two dark levels |
| stone_shaft | prism with dark corner return | 32 × 31 m to 25.9 m | over the base | M_STONE | sandy office grid and contrasting corner |
| crown | three flat stepped prisms | three 3.7 m levels | above the shaft | M_STONE | glazed setbacks |
| roof_core | three roof boxes | up to 40.8 m overall | middle and north deck | M_STONE | plant silhouette |
| street_grid | kit_casements | 90 stone openings plus 18 upper-base openings | both streets | M_PANE | punched rows |
| rear_grid | kit_panes | 48 panes | rear and court sides | M_PANE | quieter elevations |
| glazing | kit_curtain | 3 corner fields and 6 upper street strips, with wraps | corner and crown | M_PANE | horizontal and vertical glass |
| street_base | kit_shopfront, kit_shade and kit_lobby | 10 bays and 4 shade lines | both sidewalks | M_STONE / M_PAVILION | dark base and lit corner |
