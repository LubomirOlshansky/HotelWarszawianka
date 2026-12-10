# Inżynierska east, depot ranges

## 1. Identity

Low workshop and depot volumes make an opening in the street wall. The broad roof bars turn inland behind the main junction. [Street history and address photos](https://fotopolska.eu/Warszawa/u87610,ul_Inzynierska.html).

## 2. Massing

3D check: refs/inzynierska/3dtiles/inzynierska_top.png 2026-12-04

Map survey `python3 -I tools/massing_parts.py 846,-2652,929,-2552 --heights`. Coordinates are game metres. The yard-facing office and workshop volumes are about two storeys. The long roof bars are sheds.
The selected original outlines replace the underlying LoD2 runs and OSM shells. The street and
yard ranges use geometric plans, with courtyard space open between the ranges. The height scale
starts at 3.2 m per residential level and 3.7 m for office or school levels. Where courtyard walls
are hidden, the table uses the visible roof step and the map bands to judge their height.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| part at 856, -2636 | h 17.5 m (LoD2), 11 corners, 22 x 23 m, 332 m2, LoD2 roof bands 17, 19 m | Independent frontage or rear range beyond one of the selected parcels. | not ours: separate mapped parcel |
| part at 889, -2648 | h 17.5 m (LoD2), 24 corners, 36 x 23 m, 574 m2, LoD2 roof bands 17, 19 m | Independent frontage or rear range beyond one of the selected parcels. | not ours: separate mapped parcel |
| part at 913, -2561 | h 14.2 m (LoD2), 40 corners, 27 x 38 m, 616 m2, LoD2 roof bands 18, 19 m | One of the other addressed N15 frontages or court wings. | not ours: separate mapped parcel |
| part at 853, -2603 | h 10.9 m (LoD2), 11 corners, 33 x 19 m, 419 m2, LoD2 roof bands 15, 17, 19 m | One of the other addressed N15 frontages or court wings. | not ours: separate mapped parcel |
| Inżynierska depot entrance hall (892, -2591) | h 7.6 m (LoD2), 13 corners, 59 x 19 m, 981 m2, LoD2 roof bands 6, 7 m | Long broad charcoal shed stands back from the street entrance. | fixed: eave 6.3 m, top 8.4 m |
| Near Inżynierska, short low office (904, -2573) | h 7.6 m (LoD2), 23 corners, 44 x 22 m, 749 m2, shared parent outline of 2 ranges, LoD2 roof bands 10 m | Low grey deck and two-storey wall at the south end of the yard complex. | fixed: eave 9.3 m, top 9.3 m |
| Lower office rear workshop | Inside the same outline at 904, -2573 | Lower grey workshop roof continues back in the same outline. | fixed: eave 7.7 m, top 9.5 m |
| Depot yard entrance lodge (867, -2582) | h 4.3 m (LoD2), 6 corners, 16 x 8 m, 70 m2 | Single-storey small roof beside the depot entrance gap. | fixed: eave 3.2 m, top 3.2 m |
| Inżynierska depot north shed (882, -2624) | h 4.3 m (LoD2), 32 corners, 62 x 18 m, 1012 m2, shared parent outline of 2 ranges, LoD2 roof bands 5, 8, 10 m | Long blue-grey roofs behind the red-roofed street house. | fixed: eave 5.2 m, top 7.1 m |
| Inżynierska depot far shop | Inside the same outline at 882, -2624 | Plateau above the deeper former workshops, with a grey ridge. | fixed: eave 6.9 m, top 9.1 m |
| part at 918, -2618 | h 4.3 m (LoD2), 6 corners, 17 x 5 m, 74 m2, LoD2 roof bands 4 m | Low parking, service or yard structure away from the modelled ranges. | not ours: separate mapped parcel |
| part at 919, -2649 | h 4.3 m (LoD2), 9 corners, 19 x 10 m, 159 m2, LoD2 roof bands 5 m | Low parking, service or yard structure away from the modelled ranges. | not ours: separate mapped parcel |

## 3. Facade

The daylight photo set is under `refs/inzynierska/photos/`,
with Mapillary angles by intersection and the dated Fotopolska address views. The visible opening
groups below are the facade plan. The readable runs are taken from the address photos and the orbit faces. The tree-covered ends retain the spacing seen in the oblique views. Ground floors are separate from the upper rows.

| face | kit_rhythm widths | upper rows | pattern |
| --- | --- | --- | --- |
| Depot street lodge and doors | `[1.4, -0.8, 1.5, 1.5, 1]` | 1 | entrance recess between plain low sheds |
| Workshop range facing the yard | `[1.2, 1.2, 1.2, -1.8, 1.5, 1.5]` | 1 | existing wide work doors and strip of glass |

Use `Bars.CROSS` on older frames and `Bars.MULLION` on replacement casements. On the pre-war
fronts, use `kit_tenement_window` with lintel or hood heads where the stone reads, and lean
`kit_casements` elsewhere. Add the photographed balcony stacks with `kit_balcony_run` or
recessed `kit_loggia` on the post-war and newer flats. Courtyard windows use simple panes.
Shade the eaves and shop glass with `kit_shade`.

Depot street lodge and doors follows `[1.4, -0.8, 1.5, 1.5, 1] / [1.4, -0.8, 1.5, 1.5, 1]` across its separate wall segments.

The principal yard workshop has two wide service doors. The office behind the lower street lodge repeats the short door rhythm.

## 4. Roof

Read the roof colours and divisions in refs/inzynierska/3dtiles/inzynierska_top.png. The eave and top of each bar are in
the Massing table. Dark roof planes are felt or worn grey sheet. The brighter roof planes
use zinc grey, muted tile or painted metal where indicated. Retain open courts and the
roof height changes at party walls. The flat service and apartment decks keep their signed profiles.

## 5. Colour and material

Wall `#968479`, accent `#554a44`, frames `#cfc6b6`. Preserve the cream
plaster, warmer exposed brick and grey rear patches defined by the individual volumes.
Use M_STONE for walls and roofs and M_PANE for the upper windows. The lean frame and accent
stay visually distinct on the street elevation.

## 6. Ground

Follow the street grade at each parcel and the set-back sidewalk line on the south side of Wileńska.
Preserve the open courtyard floors. Use a dark `kit_gateway` surround at photographed court entrances
where the yard survey shows an accessible court. The yard run used baked OSM geometry and open
LoD2 footprint evidence. Historic covered passages require confirmation on the photos.
Use `kit_shopfront` for workshop doors and low service glazing. Use generic Polish categories or invented shop names.

## 7. Night and hours

Night check: no night photo (address searches yielded daylight or event coverage), family default

Family: screens and shop glass

Profile: industrial

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | principal workshop entry and street lodge door | warm amber | dusk to dawn | kit_lobby and M_PAVILION |

By day and in rain: Low sun catches the fronts of the low sheds. In rain the large dark roof planes frame the warm entry glass.

## 8. Detail level and budget

L2 triangle budget 725. Facade build estimate 447, including 215 for
the signed massing.
The allowance covers window bars and sills, eave and base fields, entrance glass, fascia
lettering where present, and conservative counts of courtyard panes.

```sh
python3 -I tools/facade_budget.py casement:13 shopfront:3 panes:21 --base=297 --budget=725
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| range-1 | flat roof over wall ring | 23.1 × 19.1 m, top 9.3 m | Near Inżynierska, short low office | M_STONE | Low grey deck and two-storey wall at the south end of the yard complex. |
| range-2 | gable roof over wall ring | 21.2 × 23.3 m, top 9.5 m | Lower office rear workshop | M_STONE | Lower grey workshop roof continues back in the same outline. |
| range-3 | gable roof over wall ring | 30.0 × 61.7 m, top 8.4 m | Inżynierska depot entrance hall | M_STONE | Long broad charcoal shed stands back from the street entrance. |
| range-4 | flat roof over wall ring | 15.4 × 7.9 m, top 3.2 m | Depot yard entrance lodge | M_STONE | Single-storey small roof beside the depot entrance gap. |
| range-5 | gable roof over wall ring | 26.3 × 31.9 m, top 7.1 m | Inżynierska depot north shed | M_STONE | Long blue-grey roofs behind the red-roofed street house. |
| range-6 | gable roof over wall ring | 24.7 × 31.1 m, top 9.1 m | Inżynierska depot far shop | M_STONE | Plateau above the deeper former workshops, with a grey ridge. |
| street-bays | kit_casements and kit_rhythm | 9 upper openings in the front plan | street faces in the rhythm table | M_PANE and M_STONE | Street grouping and setback floors |
| yard-panes | kit_panes, regular rows | allowance 24 panes | rear and court faces | M_PANE | Secondary elevations |
| ground-openings | kit_gateway and kit_shopfront and kit_lobby | 2 planned shop bays and 1 court passages | pavement or setback entries | M_PAVILION and M_STONE | Access and ground-floor use |
