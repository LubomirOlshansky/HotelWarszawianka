# Inżynierska 6–10

## 1. Identity

A red hipped roof caps the yellow corner at Mała. The low infill at no. 8 steps up to the chamfered 11 Listopada corner and its long wing. [Street history and address photos](https://fotopolska.eu/Warszawa/u87610,ul_Inzynierska.html).

## 2. Massing

3D check: refs/inzynierska/3dtiles/inzynierska_top.png 2026-12-04

Map survey `python3 -I tools/massing_parts.py 776,-2691,871,-2582 --heights`. Coordinates are game metres. Four or five storeys are about 13–16 m in modern flats. The higher pre-war eaves retain tall ground floors and older floor-to-floor heights.
The selected original outlines replace the underlying LoD2 runs and OSM shells. The street and
yard ranges use geometric plans, with courtyard space open between the ranges. The height scale
starts at 3.2 m per residential level and 3.7 m for office or school levels. Where courtyard walls
are hidden, the table uses the visible roof step and the map bands to judge their height.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Inżynierska 10 frontage (809, -2652) | h 20.8 m (LoD2), 17 corners, 31 x 24 m, 476 m2, shared parent outline of 2 ranges, LoD2 roof bands 23, 24 m | Five ochre levels on chamfered plan and a darker ridge. | fixed: eave 18.0 m, top 20.6 m |
| Inżynierska 10 back wing | Inside the same outline at 809, -2652 | Parallel higher roof wing around the small back yard. | fixed: eave 17.0 m, top 19.5 m |
| part at 818, -2662 | h 20.8 m (LoD2), 9 corners, 12 x 7 m, 75 m2, LoD2 roof bands 23, 25 m | Independent frontage or rear range beyond one of the selected parcels. | not ours: separate mapped parcel |
| part at 832, -2670 | h 20.8 m (LoD2), 16 corners, 23 x 10 m, 156 m2, LoD2 roof bands 16 m | Independent frontage or rear range beyond one of the selected parcels. | not ours: separate mapped parcel |
| part at 836, -2662 | h 20.8 m (LoD2), 13 corners, 23 x 14 m, 295 m2, LoD2 roof bands 11, 12 m | Independent frontage or rear range beyond one of the selected parcels. | not ours: separate mapped parcel |
| part at 856, -2636 | h 17.5 m (LoD2), 11 corners, 22 x 23 m, 332 m2, LoD2 roof bands 17, 19 m | Independent frontage or rear range beyond one of the selected parcels. | not ours: separate mapped parcel |
| Inżynierska 10 corner return (799, -2669) | h 14.2 m (LoD2), 34 corners, 47 x 15 m, 533 m2, shared parent outline of 2 ranges, LoD2 roof bands 20 m | Pale tall corner and shallow grey roof at 11 Listopada. | fixed: eave 16.1 m, top 18.4 m |
| 11 Listopada return wing | Inside the same outline at 799, -2669 | Long return leaves a narrow open interior yard. | fixed: eave 16.1 m, top 18.4 m |
| part at 850, -2689 | h 14.2 m (LoD2), 20 corners, 49 x 14 m, 567 m2, LoD2 roof bands 20 m | Independent frontage or rear range beyond one of the selected parcels. | not ours: separate mapped parcel |
| part at 861, -2676 | h 14.2 m (LoD2), 41 corners, 33 x 24 m, 535 m2, LoD2 roof bands 7, 15, 16 m | Independent frontage or rear range beyond one of the selected parcels. | not ours: separate mapped parcel |
| Inżynierska 6 stepped corner (853, -2603) | h 10.9 m (LoD2), 11 corners, 33 x 19 m, 419 m2, LoD2 roof bands 15, 17, 19 m | Four yellow levels, very wide red hipped roof at Mała. | fixed: eave 13.4 m, top 16.7 m |
| Inżynierska 8 low infill (828, -2625) | h 7.6 m (LoD2), 15 corners, 27 x 16 m, 333 m2, LoD2 roof bands 8, 9 m | Two-storey low brick section between the yellow and cream blocks. | fixed: eave 6.5 m, top 8.5 m |
| part at 867, -2582 | h 4.3 m (LoD2), 6 corners, 16 x 8 m, 70 m2 | Low parking, service or yard structure away from the modelled ranges. | not ours: separate mapped parcel |

## 3. Facade

The daylight photo set is under `refs/inzynierska/photos/`,
with Mapillary angles by intersection and the dated Fotopolska address views. The visible opening
groups below are the facade plan. The readable runs are taken from the address photos and the orbit faces. The tree-covered ends retain the spacing seen in the oblique views. Ground floors are separate from the upper rows.

| face | kit_rhythm widths | upper rows | pattern |
| --- | --- | --- | --- |
| 6, Inżynierska | `[1, 1, 1.2, 1, 1.3, 1, 1.2, 1, 1]` | 3 | yellow plaster and tall dark gate |
| 6, Mała | `[1, 1, 1.2, 1, 1]` | 3 | short ochre return and red roof |
| 8, Inżynierska | `[1, 1.4, 1.4, 1, 1, 1]` | 1 | low industrial brick and small openings |
| 10, Inżynierska | `[1, 1, 1.25, 1, 1, 1.25, 1, 1, 1.25, 1, 1]` | 4 | ochre bevel, balcony stacks |
| 10, 11 Listopada | `[1, 1, 1, 1.2, 1, 1, 1, 1.2, 1, 1, 1, 1]` | 4 | long narrow return with tall lower band |

Use `Bars.CROSS` on older frames and `Bars.MULLION` on replacement casements. On the pre-war
fronts, use `kit_tenement_window` with lintel or hood heads where the stone reads, and lean
`kit_casements` elsewhere. Add the photographed balcony stacks with `kit_balcony_run` or
recessed `kit_loggia` on the post-war and newer flats. Courtyard windows use simple panes.
Shade the eaves and shop glass with `kit_shade`.

Brick or plaster surrounds mark the dark gateways on 6, 8, 10.

The occupied bay carries the original game fascia **BAR ZAWIAS** (Hinge Bar); the neighbouring shop signs remain plain colour fields.

10, Inżynierska follows `[1, 1, 1.25, 1, 1, 1.25, 1] / [1, 1.25, 1, 1]` across its separate wall segments.

10, 11 Listopada follows `[1, 1, 1, 1.2] / [1, 1, 1, 1.2, 1, 1, 1, 1]` across its separate wall segments.

The balcony stacks use bay numbers counted along each wall segment. 6, Inżynierska (slab balconies on 3, 7); 6, Mała (slab balconies on 3); 10, Inżynierska (slab balconies on 2, 5 / 2, 3); 10, 11 Listopada (slab balconies on 2 / 3, 7).

Short, plain chimney stacks mark the pitched roof ranges listed in the massing notes.

## 4. Roof

Read the roof colours and divisions in refs/inzynierska/3dtiles/inzynierska_top.png. The eave and top of each bar are in
the Massing table. Dark roof planes are felt or worn grey sheet. The brighter roof planes
use zinc grey, muted tile or painted metal where indicated. Retain open courts and the
roof height changes at party walls. Short brick stacks mark the older roof ridges where visible.

## 5. Colour and material

Wall `#b4a08a`, accent `#624943`, frames `#eee4d1`. Preserve the cream
plaster, warmer exposed brick and grey rear patches defined by the individual volumes.
Use M_STONE for walls and roofs and M_PANE for the upper windows. The lean frame and accent
stay visually distinct on the street elevation.

## 6. Ground

Follow the street grade at each parcel and the set-back sidewalk line on the south side of Wileńska.
Preserve the open courtyard floors. Use a dark `kit_gateway` surround at photographed court entrances
where the yard survey shows an accessible court. The yard run used baked OSM geometry and open
LoD2 footprint evidence. Historic covered passages require confirmation on the photos.
Use `kit_shopfront` for corner bar and service shops. Use generic Polish categories or invented shop names.

## 7. Night and hours

Night check: no night photo (address searches yielded daylight or event coverage), family default

Family: residential grid, screens and shop glass

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| stairwells | court-facing stairs of 6 and 10 | predominantly warm, with occasional cool panes | domestic hours, fewer panes late | kit_stair_strip |
| lobby | entries at 6 and 10, gateway overlights at 6, 8 and 10, and the bar glass at 6 | warm amber | dusk to dawn at entries and gateways, evening at signed shops and bars | kit_lobby, kit_crown_band and M_PAVILION |
| letters | BAR ZAWIAS at 6, Inżynierska | warm cream | dusk to dawn | kit_edge_line and merged pixel lettering (M_LAMP) |

By day and in rain: The ochre Mała corner warms at dusk. In the wet-night palette the warm bar glass and fascia sit against cooler rooms and darker gates.

## 8. Detail level and budget

L2 triangle budget 3050. Facade build estimate 3032, including 250 for
the signed massing. An L2 budget exception covers the multiple street fronts.
The allowance covers window bars and sills, eave and base fields, entrance glass, fascia
lettering where present, and conservative counts of courtyard panes.

```sh
python3 -I tools/facade_budget.py balcony_run:20 casement:162 gateway:3 shopfront:7 tenement_window:5 panes:70 stair_strip:2:5 chimney:3 --base=1254 --budget=3050
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| range-1 | hip roof over wall ring | 36.3 × 16.8 m, top 16.7 m | Inżynierska 6 stepped corner | M_STONE | Four yellow levels, very wide red hipped roof at Mała. |
| range-2 | gable roof over wall ring | 27.0 × 15.9 m, top 8.5 m | Inżynierska 8 low infill | M_STONE | Two-storey low brick section between the yellow and cream blocks. |
| range-3 | hip roof over wall ring | 28.9 × 13.0 m, top 20.6 m | Inżynierska 10 frontage | M_STONE | Five ochre levels on chamfered plan and a darker ridge. |
| range-4 | gable roof over wall ring | 17.7 × 13.2 m, top 19.5 m | Inżynierska 10 back wing | M_STONE | Parallel higher roof wing around the small back yard. |
| range-5 | gable roof over wall ring | 17.7 × 14.2 m, top 18.4 m | Inżynierska 10 corner return | M_STONE | Pale tall corner and shallow grey roof at 11 Listopada. |
| range-6 | gable roof over wall ring | 20.8 × 31.5 m, top 18.4 m | 11 Listopada return wing | M_STONE | Long return leaves a narrow open interior yard. |
| street-bays | kit_tenement_window and kit_casements and kit_rhythm | 140 upper openings in the front plan | street faces in the rhythm table | M_PANE and M_STONE | Street grouping and setback floors |
| yard-panes | kit_panes, regular rows | allowance 72 panes | rear and court faces | M_PANE | Secondary elevations |
| ground-openings | kit_gateway and kit_shopfront and kit_lobby | 5 planned shop bays and 2 court passages | pavement or setback entries | M_PAVILION and M_STONE | Access and ground-floor use |
