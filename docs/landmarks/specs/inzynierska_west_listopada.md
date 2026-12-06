# Inżynierska 9–11

## 1. Identity

The dark street wall at no. 9 rises beside the cream corner at 11 Listopada. Long wings form the courts inside the railway-shaped block. [Street history and address photos](https://fotopolska.eu/Warszawa/u87610,ul_Inzynierska.html).

## 2. Massing

3D check: refs/inzynierska/3dtiles/inzynierska_top.png 2026-12-04

Map survey `python3 -I tools/massing_parts.py 725,-2662,796,-2587 --heights`. Coordinates are game metres. Four or five storeys are about 13–16 m in modern flats. The higher pre-war eaves retain tall ground floors and older floor-to-floor heights.
The selected original outlines replace the underlying LoD2 runs and OSM shells. The street and
yard ranges use geometric plans, with courtyard space open between the ranges. The height scale
starts at 3.2 m per residential level and 3.7 m for office or school levels. Where courtyard walls
are hidden, the table uses the visible roof step and the map bands to judge their height.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| part at 733, -2614 | h 24.1 m (LoD2), 28 corners, 24 x 19 m, 356 m2, LoD2 roof bands 20, 24, 25 m | Independent frontage or rear range beyond one of the selected parcels. | not ours: separate mapped parcel |
| Inżynierska 11 corner range (747, -2646) | h 20.8 m (LoD2), 24 corners, 34 x 19 m, 442 m2, shared parent outline of 2 ranges, LoD2 roof bands 20, 22 m | Five light levels and a clipped street corner. | fixed: eave 18.6 m, top 21.0 m |
| Inżynierska 11 Listopada return | Inside the same outline at 747, -2646 | Roadside return ends above the open yard to the south. | fixed: eave 18.1 m, top 20.4 m |
| Inżynierska 11 southeast range (757, -2627) | h 20.8 m (LoD2), 18 corners, 32 x 18 m, 338 m2, shared parent outline of 2 ranges, LoD2 roof bands 20, 22 m | Pale five-storey range beside the taller brick end at 11 Listopada. | fixed: eave 18.3 m, top 20.9 m |
| Inżynierska 11 southeast wing | Inside the same outline at 757, -2627 | Slender separate grey wing between the courts. | fixed: eave 16.8 m, top 18.8 m |
| Inżynierska 9 street house (758, -2607) | h 17.5 m (LoD2), 15 corners, 43 x 24 m, 848 m2, shared parent outline of 4 ranges, LoD2 roof bands 20, 22 m | Five pre-war levels, darker plaster and long grey ridge. | fixed: eave 18.1 m, top 20.4 m |
| Inżynierska 9 southeast arm | Inside the same outline at 758, -2607 | Secondary wing runs toward the rear between two open yards. | fixed: eave 16.8 m, top 18.8 m |
| Inżynierska 9 northwest arm | Inside the same outline at 758, -2607 | Long roof down the other side of the dark rectangular court. | fixed: eave 17.2 m, top 19.3 m |
| Inżynierska 9 rear crosswing | Inside the same outline at 758, -2607 | Grey bar at the yard head with a low jog. | fixed: eave 15.5 m, top 17.6 m |
| part at 775, -2587 | h 17.5 m (LoD2), 10 corners, 52 x 26 m, 1077 m2, LoD2 roof bands 20, 21 m | One of the other addressed N15 frontages or court wings. | not ours: separate mapped parcel |
| part at 736, -2599 | h 4.3 m (OSM tag only), 6 corners, 6 x 4 m, 19 m2 | Low parking, service or yard structure away from the modelled ranges. | not ours: separate mapped parcel |
| part at 742, -2595 | h 4.3 m (LoD2), 7 corners, 8 x 3 m, 20 m2 | Low parking, service or yard structure away from the modelled ranges. | not ours: separate mapped parcel |
| part at 748, -2612 | h 4.3 m (LoD2), 4 corners, 6 x 3 m, 14 m2 | Low parking, service or yard structure away from the modelled ranges. | not ours: separate mapped parcel |

## 3. Facade

The daylight photo set is under `refs/inzynierska/photos/`,
with Mapillary angles by intersection and the dated Fotopolska address views. The visible opening
groups below are the facade plan. The readable runs are taken from the address photos and the orbit faces. The tree-covered ends retain the spacing seen in the oblique views. Ground floors are separate from the upper rows.

| face | kit_rhythm widths | upper rows | pattern |
| --- | --- | --- | --- |
| 9, Inżynierska | `[1, 1, 1.1, 1, 1, 1.1, 1, 1, 1]` | 4 | dark brick run, arched gateway |
| 11, Inżynierska | `[1, 1, 1.2, 1, 1, 1.2, 1, 1, 1, 1, 1, 1]` | 4 | pale corner with paired balcony accents |
| 11, 11 Listopada | `[1, 1, 1.15, 1, 1, 1, 1, 1.15, 1]` | 4 | pale return on tram street |

Use `Bars.CROSS` on older frames and `Bars.MULLION` on replacement casements. On the pre-war
fronts, use `kit_tenement_window` with lintel or hood heads where the stone reads, and lean
`kit_casements` elsewhere. Add the photographed balcony stacks with `kit_balcony_run` or
recessed `kit_loggia` on the post-war and newer flats. Courtyard windows use simple panes.
Shade the eaves and shop glass with `kit_shade`.

Brick or plaster surrounds mark the dark gateways on 9, 11.

The occupied bay carries the original game fascia **SKLEP** (Shop); the neighbouring shop signs remain plain colour fields.

11, Inżynierska follows `[1, 1, 1.2, 1, 1, 1.2] / [1, 1, 1, 1, 1, 1]` across its separate wall segments.

11, 11 Listopada follows `[1, 1, 1.15] / [1, 1, 1, 1, 1.15, 1]` across its separate wall segments.

The balcony stacks use bay numbers counted along each wall segment. 9, Inżynierska (slab balconies on 2, 7); 11, Inżynierska (slab balconies on 2, 5 / 2, 5); 11, 11 Listopada (slab balconies on 2 / 2, 5).

Short, plain chimney stacks mark the pitched roof ranges listed in the massing notes.

## 4. Roof

Read the roof colours and divisions in refs/inzynierska/3dtiles/inzynierska_top.png. The eave and top of each bar are in
the Massing table. Dark roof planes are felt or worn grey sheet. The brighter roof planes
use zinc grey, muted tile or painted metal where indicated. Retain open courts and the
roof height changes at party walls. Short brick stacks mark the older roof ridges where visible.

## 5. Colour and material

Wall `#a89f91`, accent `#62504b`, frames `#eee8da`. Preserve the cream
plaster, warmer exposed brick and grey rear patches defined by the individual volumes.
Use M_STONE for walls and roofs and M_PANE for the upper windows. The lean frame and accent
stay visually distinct on the street elevation.

## 6. Ground

Follow the street grade at each parcel and the set-back sidewalk line on the south side of Wileńska.
Preserve the open courtyard floors. Use a dark `kit_gateway` surround at photographed court entrances
where the yard survey shows an accessible court. The yard run used baked OSM geometry and open
LoD2 footprint evidence. Historic covered passages require confirmation on the photos.
Use `kit_shopfront` for repair and food shops. Use generic Polish categories or invented shop names.

## 7. Night and hours

Night check: no night photo (address searches yielded daylight or event coverage), family default

Family: residential grid, screens and shop glass

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| stairwells | court-facing stairs of 9 and 11 | predominantly warm, with occasional cool panes | domestic hours, fewer panes late | kit_stair_strip |
| lobby | gateway overlights at 9 and 11, the corner entry at 11 and the shop glass at 9 | warm amber | dusk to dawn at entries and gateways, evening at signed shops and bars | kit_lobby, kit_crown_band and M_PAVILION |
| letters | SKLEP at 9, Inżynierska | warm cream | dusk to dawn | kit_edge_line and merged pixel lettering (M_LAMP) |

By day and in rain: The corner at no. 11 warms at dusk while the darker brick of no. 9 keeps its shadow. Wet weather cools the glass around the warm gates.

## 8. Detail level and budget

L2 triangle budget 2850. Facade build estimate 2724, including 304 for
the signed massing.
The allowance covers window bars and sills, eave and base fields, entrance glass, fascia
lettering where present, and conservative counts of courtyard panes.

```sh
python3 -I tools/facade_budget.py balcony_run:18 casement:137 gateway:3 shopfront:5 panes:111 stair_strip:2:5 chimney:3 --base=1174 --budget=2850
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| range-1 | gable roof over wall ring | 24.7 × 12.6 m, top 20.4 m | Inżynierska 9 street house | M_STONE | Five pre-war levels, darker plaster and long grey ridge. |
| range-2 | gable roof over wall ring | 7.3 × 19.1 m, top 18.8 m | Inżynierska 9 southeast arm | M_STONE | Secondary wing runs toward the rear between two open yards. |
| range-3 | gable roof over wall ring | 7.6 × 19.1 m, top 19.3 m | Inżynierska 9 northwest arm | M_STONE | Long roof down the other side of the dark rectangular court. |
| range-4 | gable roof over wall ring | 21.8 × 8.3 m, top 17.6 m | Inżynierska 9 rear crosswing | M_STONE | Grey bar at the yard head with a low jog. |
| range-5 | gable roof over wall ring | 18.3 × 11.8 m, top 20.9 m | Inżynierska 11 southeast range | M_STONE | Pale five-storey range beside the taller brick end at 11 Listopada. |
| range-6 | gable roof over wall ring | 7.4 × 19.7 m, top 18.8 m | Inżynierska 11 southeast wing | M_STONE | Slender separate grey wing between the courts. |
| range-7 | gable roof over wall ring | 18.7 × 11.7 m, top 21.0 m | Inżynierska 11 corner range | M_STONE | Five light levels and a clipped street corner. |
| range-8 | gable roof over wall ring | 14.8 × 21.1 m, top 20.4 m | Inżynierska 11 Listopada return | M_STONE | Roadside return ends above the open yard to the south. |
| street-bays | kit_tenement_window and kit_casements and kit_rhythm | 120 upper openings in the front plan | street faces in the rhythm table | M_PANE and M_STONE | Street grouping and setback floors |
| yard-panes | kit_panes, regular rows | allowance 78 panes | rear and court faces | M_PANE | Secondary elevations |
| ground-openings | kit_gateway and kit_shopfront and kit_lobby | 4 planned shop bays and 2 court passages | pavement or setback entries | M_PAVILION and M_STONE | Access and ground-floor use |
