# Wileńska south, nos. 10–14

## 1. Identity

Three perpendicular flat slabs give way to white apartment infill with stepped roofs and a low courtyard deck beyond Konopacka. [Street history and address photos](https://varsavianista.pl/index.php/2021/03/27/wilenska-przerwana-kariera-wielkomiejskiej-ulicy/).

## 2. Massing

3D check: refs/wilenska_east/3dtiles/wilenska_east_top.png 2026-12-04

Map survey `python3 -I tools/massing_parts.py 1040,-2717,1209,-2547 --heights`. Coordinates are game metres. Four or five storeys are about 13–16 m in modern flats. The higher pre-war eaves retain tall ground floors and older floor-to-floor heights.
The selected original outlines replace the underlying LoD2 runs and OSM shells. The street and
yard ranges use geometric plans, with courtyard space open between the ranges. The height scale
starts at 3.2 m per residential level and 3.7 m for office or school levels. Where courtyard walls
are hidden, the table uses the visible roof step and the map bands to judge their height.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Wileńska 14 main range (1166, -2685) | h 30.7 m (LoD2), 21 corners, 61 x 49 m, 1812 m2, shared parent outline of 4 ranges, LoD2 roof bands 7, 19, 22 m | White contemporary block has a stepped flat roof and stands back beyond the corner verge. | fixed: eave 21.5 m, top 21.5 m |
| Wileńska 14 east wing | Inside the same outline at 1166, -2685 | Second white flat-roofed wing rises behind the street range. | fixed: eave 19.0 m, top 19.0 m |
| Wileńska 14 west wing | Inside the same outline at 1166, -2685 | West return makes the other side of the planted court. | fixed: eave 20.7 m, top 20.7 m |
| Wileńska 14 planted rear terrace | Inside the same outline at 1166, -2685 | An open deck at the foot of the two white wings. | fixed: eave 6.3 m, top 6.3 m |
| part at 1060, -2700 | h 24.1 m (LoD2), 9 corners, 47 x 13 m, 611 m2, LoD2 roof bands 24, 25 m | One of the other addressed N15 frontages or court wings. | not ours: separate mapped parcel |
| part at 1105, -2715 | h 20.8 m (LoD2), 8 corners, 28 x 23 m, 521 m2, LoD2 roof bands 24, 25 m | One of the other addressed N15 frontages or court wings. | not ours: separate mapped parcel |
| Wileńska 10/10A slab (1056, -2581) | h 17.5 m (LoD2), 11 corners, 31 x 16 m, 427 m2, LoD2 roof bands 20 m | Five-level narrow slab, with stepped west face and a grey end range. | fixed: eave 16.8 m, top 16.8 m |
| part at 1063, -2667 | h 17.5 m (LoD2), 64 corners, 24 x 35 m, 614 m2, LoD2 roof bands 23, 25 m | One of the other addressed N15 frontages or court wings. | not ours: separate mapped parcel |
| Wileńska 10/10A south end (1072, -2564) | h 17.5 m (LoD2), 6 corners, 21 x 13 m, 259 m2 | The same five storeys continue to the southern end under a greyer flat deck. | fixed: 16.4 m deck beside the 16.8 m north range |
| Wileńska 12 west slab (1090, -2600) | h 17.5 m (LoD2), 8 corners, 51 x 12 m, 609 m2, LoD2 roof bands 19 m | Five levels and single continuous grey roof, deep green front setback. | fixed: eave 16.2 m, top 16.2 m |
| Wileńska 12 east slab (1118, -2610) | h 17.5 m (LoD2), 7 corners, 51 x 12 m, 602 m2, LoD2 roof bands 19 m | Matching narrow five-level slab toward Konopacka. | fixed: eave 16.2 m, top 16.2 m |
| Lidl at 1189, -2655 | h 4.3 m (LoD2), 7 corners, 76 x 26 m, 1996 m2, LoD2 roof bands 9, 11, 13 m | Low parking, service or yard structure away from the modelled ranges. | not ours: separate mapped parcel |
| Wileńska 14 lower podium (1156, -2664) | h 4.3 m (OSM tag only), 22 corners, 48 x 34 m, 912 m2, LoD2 roof bands 8, 19, 22 m | Low plinth under the smaller planted terrace near the supermarket. | fixed: eave 3.7 m, top 3.7 m |

## 3. Facade

The daylight photo set is under `refs/wilenska/photos/`,
with Mapillary angles by intersection and the dated Fotopolska address views. The visible opening
groups below are the facade plan. The readable runs are taken from the address photos and the orbit faces. The tree-covered ends retain the spacing seen in the oblique views. Ground floors are separate from the upper rows.

| face | kit_rhythm widths | upper rows | pattern |
| --- | --- | --- | --- |
| 10/10A, Wileńska head | `[1, 1, -0.6, 1, 1]` | 4 | simple pale end above grass |
| 10/10A, west long side | `[1, 1.4, 1, 1.4, 1, -0.8, 1, 1.4, 1]` | 4 | balcony doors on the long side |
| 12 west, Wileńska head | `[1, 1, -0.8, 1, 1]` | 4 | narrow grey end |
| 12 east, Wileńska head | `[1, 1, -0.8, 1, 1]` | 4 | narrow beige end |
| 12 west slab, outer long side | `[1, 1, 1.35, 1, 1, -0.8, 1, 1.35, 1, 1, 1.35, 1]` | 4 | long row between two stair cores |
| 12 east slab, Konopacka | `[1, 1.35, 1, 1, 1.35, 1, -0.8, 1, 1, 1.35, 1, 1]` | 4 | long return with balcony stacks |
| 14, Wileńska | `[1.35, 1, 1.35, 1, 1.35, 1.35, 1, -0.7, 1.35, 1, 1.35]` | 6 | white recessed balcony stacks over the shop base |
| 14, Konopacka return | `[1.3, 1, 1.3, -0.7, 1, 1.3, 1, 1.3]` | 5 | alternating white bays and dark recesses |

Use `Bars.CROSS` on older frames and `Bars.MULLION` on replacement casements. On the pre-war
fronts, use `kit_tenement_window` with lintel or hood heads where the stone reads, and lean
`kit_casements` elsewhere. Add the photographed balcony stacks with `kit_balcony_run` or
recessed `kit_loggia` on the post-war and newer flats. Courtyard windows use simple panes.
Shade the eaves and shop glass with `kit_shade`.

The occupied bay carries the original game fascia **SKLEP** (Shop); the neighbouring shop signs remain plain colour fields.

10/10A, west long side follows `[1] / [1.4, 1] / [1.4, 1, -0.8] / [1, 1.4, 1]` across its separate wall segments.

14, Wileńska follows `[1.35, 1, 1.35, 1, 1.35] / [1.35, 1, -0.7, 1.35, 1, 1.35]` across its separate wall segments.

14, Konopacka return follows `[1.3, 1, 1.3, -0.7, 1] / [1.3, 1, 1.3]` across its separate wall segments.

The balcony stacks use bay numbers counted along each wall segment. 10/10A, west long side (slab balconies on none / 1 / 1 / 2); 12 west slab, outer long side (slab balconies on 3, 7, 10); 12 east slab, Konopacka (slab balconies on 2, 5, 9); 14, Wileńska (loggias on 1, 3, 5 / 1, 3, 5); 14, Konopacka return (loggias on 1, 3 / 1, 3).

## 4. Roof

Read the roof colours and divisions in refs/wilenska_east/3dtiles/wilenska_east_top.png. The eave and top of each bar are in
the Massing table. Dark roof planes are felt or worn grey sheet. The brighter roof planes
use zinc grey, muted tile or painted metal where indicated. Retain open courts and the
roof height changes at party walls. The flat service and apartment decks keep their signed profiles.

## 5. Colour and material

Wall `#d9d5c9`, accent `#596066`, frames `#f6f3eb`. Preserve the cream
plaster, warmer exposed brick and grey rear patches defined by the individual volumes.
Use M_STONE for walls and roofs and M_PANE for the upper windows. The lean frame and accent
stay visually distinct on the street elevation.

## 6. Ground

Follow the street grade at each parcel and the set-back sidewalk line on the south side of Wileńska.
Preserve the open courtyard floors. Use a dark `kit_gateway` surround at photographed court entrances
where the yard survey shows an accessible court. The yard run used baked OSM geometry and open
LoD2 footprint evidence. Historic covered passages require confirmation on the photos.
Use `kit_shopfront` for broad service and retail bays. Use generic Polish categories or invented shop names.

## 7. Night and hours

Night check: no night photo (address searches yielded daylight or event coverage), family default

Family: residential grid, screens and shop glass

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| stairwells | court side of the main range at 14 | predominantly warm, with occasional cool panes | domestic hours, fewer panes late | kit_stair_strip |
| lobby | street and return entries at 10/10A, 12 and 14, and the shop at 14 | warm amber | dusk to dawn at entries and gateways, evening at signed shops and bars | kit_lobby and M_PAVILION |
| letters | SKLEP at 14, Wileńska | warm cream | dusk to dawn | kit_edge_line and merged pixel lettering (M_LAMP) |

By day and in rain: The white outer frames at no. 14 warm in low sun and the recessed loggia glazing stays cool. In rain the corner shop sits below darker rows of balcony glass.

## 8. Detail level and budget

L2 triangle budget 5000. Facade build estimate 4139, including 153 for
the signed massing. An L2 budget exception covers the multiple street fronts.
The allowance covers window bars and sills, eave and base fields, entrance glass, fascia
lettering where present, and conservative counts of courtyard panes.

```sh
python3 -I tools/facade_budget.py balcony_run:18 casement:256 shopfront:5 loggia:56 panes:323 stair_strip:1:5 --base=975 --budget=5000
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| range-1 | flat roof over wall ring | 16.1 × 30.7 m, top 16.8 m | Wileńska 10/10A slab | M_STONE | Five-level narrow slab, with stepped west face and a grey end range. |
| range-2 | flat roof over wall ring | 12.4 × 50.8 m, top 16.2 m | Wileńska 12 west slab | M_STONE | Five levels and single continuous grey roof, deep green front setback. |
| range-3 | flat roof over wall ring | 12.3 × 50.7 m, top 16.2 m | Wileńska 12 east slab | M_STONE | Matching narrow five-level slab toward Konopacka. |
| range-4 | flat roof over wall ring | 61.3 × 18.6 m, top 21.5 m | Wileńska 14 main range | M_STONE | White contemporary block has a stepped flat roof and stands back beyond the corner verge. |
| range-5 | flat roof over wall ring | 19.0 × 30.9 m, top 19.0 m | Wileńska 14 east wing | M_STONE | Second white flat-roofed wing rises behind the street range. |
| range-6 | flat roof over wall ring | 16.8 × 10.3 m, top 20.7 m | Wileńska 14 west wing | M_STONE | West return makes the other side of the planted court. |
| range-7 | flat roof over wall ring | 3.6 × 21.1 m, top 6.3 m | Wileńska 14 planted rear terrace | M_STONE | An open deck at the foot of the two white wings. |
| range-8 | flat roof over wall ring | 47.8 × 33.9 m, top 3.7 m | Wileńska 14 lower podium | M_STONE | Low plinth under the smaller planted terrace near the supermarket. |
| adjoining-slab-end | flat prism | 21 × 13 m, deck 16.4 m | Wileńska 10/10A south end | M_STONE | Completes the perpendicular slab |
| street-bays | kit_casements and kit_rhythm | 263 upper openings in the front plan | street faces in the rhythm table | M_PANE and M_STONE | Street grouping and setback floors |
| yard-panes | kit_panes, regular rows | allowance 126 panes | rear and court faces | M_PANE | Secondary elevations |
| ground-openings | kit_shopfront and kit_lobby | 6 planned shop bays and 0 court passages | pavement or setback entries | M_PAVILION and M_STONE | Access and ground-floor use |
