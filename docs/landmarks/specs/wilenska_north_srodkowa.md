# Wileńska 33–39

## 1. Identity

A green mansard and a red attic mark the Konopacka end. The larger light-coloured infill extends east with its rear wing turned into the block. [Street history and address photos](https://varsavianista.pl/index.php/2021/03/27/wilenska-przerwana-kariera-wielkomiejskiej-ulicy/).

## 2. Massing

3D check: refs/wilenska_east/3dtiles/wilenska_east_top.png 2026-12-04

Map survey `python3 -I tools/massing_parts.py 1083,-2775,1177,-2691 --heights`. Coordinates are game metres. Four or five storeys are about 13–16 m in modern flats. The higher pre-war eaves retain tall ground floors and older floor-to-floor heights.
The selected original outlines replace the underlying LoD2 runs and OSM shells. The street and
yard ranges use geometric plans, with courtyard space open between the ranges. The height scale
starts at 3.2 m per residential level and 3.7 m for office or school levels. Where courtyard walls
are hidden, the table uses the visible roof step and the map bands to judge their height.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Wileńska 37/39 rear wing (1127, -2752) | h 27.4 m (LoD2), 15 corners, 15 x 34 m, 472 m2, LoD2 roof bands 26 m | Separate back-facing run leaves a broad rear court and low deck. | fixed: eave 22.7 m, top 22.7 m |
| Wileńska 35 infill (1128, -2717) | h 27.4 m (LoD2), 7 corners, 19 x 13 m, 236 m2, LoD2 roof bands 27 m | Recessed red attic over the detached-looking intermediate street block. | fixed: eave 22.1 m, top 25.5 m |
| Wileńska 37/39 frontage (1147, -2738) | h 27.4 m (LoD2), 13 corners, 48 x 12 m, 562 m2, LoD2 roof bands 27, 28 m | Larger pale infill with nearly flat graphite roof and a red parapet line. | fixed: eave 23.0 m, top 23.0 m |
| part at 1091, -2731 | h 20.8 m (LoD2), 16 corners, 18 x 21 m, 319 m2, LoD2 roof bands 23, 24 m | Independent frontage or rear range beyond one of the selected parcels. | not ours: separate mapped parcel |
| Wileńska 33 corner (1105, -2715) | h 20.8 m (LoD2), 8 corners, 28 x 23 m, 521 m2, shared parent outline of 2 ranges, LoD2 roof bands 24, 25 m | Five pale yellow-green levels with a deep stepped copper-green mansard. | fixed: eave 18.6 m, top 23.8 m |
| Wileńska 33 Konopacka return | Inside the same outline at 1105, -2715 | Green roof bends back onto the side street. | fixed: eave 18.6 m, top 23.0 m |
| part at 1107, -2723 | h 4.3 m (LoD2), 4 corners, 14 x 8 m, 118 m2 | Low parking, service or yard structure away from the modelled ranges. | not ours: separate mapped parcel |
| Wileńska 37/39 court deck (1139, -2756) | h 4.3 m (LoD2), 8 corners, 27 x 17 m, 424 m2, LoD2 roof bands 4 m | Low flat roof between the tall back wing and open planted yard. | fixed: eave 3.4 m, top 3.4 m |

## 3. Facade

The daylight photo set is under `refs/wilenska/photos/`,
with Mapillary angles by intersection and the dated Fotopolska address views. The visible opening
groups below are the facade plan. The readable runs are taken from the address photos and the orbit faces. The tree-covered ends retain the spacing seen in the oblique views. Ground floors are separate from the upper rows.

| face | kit_rhythm widths | upper rows | pattern |
| --- | --- | --- | --- |
| 33, Konopacka | `[1, 1, 1.5, 1, 1, 0.8]` | 4 | pale green on base red, bays above shop glass |
| 33, Wileńska | `[1, 1, 1, 1.4, 1, 1, 1, 1, 0.85]` | 4 | corner and tall green mansard |
| 35, Wileńska | `[1, 1.5, 1, 1.4, 1, -0.85, 1.4]` | 5 | alternating windows and balcony doors under red attic |
| 37/39, Wileńska | `[1, 1.25, 1, 1.25, 1, 1.25, 1, -0.9, 1, 1.25, 1, 1.25]` | 5 | wide infill, stacked loggias |

Use `Bars.CROSS` on older frames and `Bars.MULLION` on replacement casements. On the pre-war
fronts, use `kit_tenement_window` with lintel or hood heads where the stone reads, and lean
`kit_casements` elsewhere. Add the photographed balcony stacks with `kit_balcony_run` or
recessed `kit_loggia` on the post-war and newer flats. Courtyard windows use simple panes.
Shade the eaves and shop glass with `kit_shade`.

The occupied bay carries the original game fascia **SKLEP** (Shop); the neighbouring shop signs remain plain colour fields.

33, Konopacka follows `[1, 1, 1.5] / [1, 1, 0.8]` across its separate wall segments.

The balcony stacks use bay numbers counted along each wall segment. 35, Wileńska (loggias on 2, 4, 6); 37/39, Wileńska (loggias on 2, 4, 6, 8, 10).

Short, plain chimney stacks mark the pitched roof ranges listed in the massing notes.

## 4. Roof

Read the roof colours and divisions in refs/wilenska_east/3dtiles/wilenska_east_top.png. The eave and top of each bar are in
the Massing table. Dark roof planes are felt or worn grey sheet. The brighter roof planes
use zinc grey, muted tile or painted metal where indicated. Retain open courts and the
roof height changes at party walls. Short brick stacks mark the older roof ridges where visible.

## 5. Colour and material

Wall `#c5c7a2`, accent `#64483f`, frames `#ebe9dd`. Preserve the cream
plaster, warmer exposed brick and grey rear patches defined by the individual volumes.
Use M_STONE for walls and roofs and M_PANE for the upper windows. The lean frame and accent
stay visually distinct on the street elevation.

## 6. Ground

Follow the street grade at each parcel and the set-back sidewalk line on the south side of Wileńska.
Preserve the open courtyard floors. Use a dark `kit_gateway` surround at photographed court entrances
where the yard survey shows an accessible court. The yard run used baked OSM geometry and open
LoD2 footprint evidence. Historic covered passages require confirmation on the photos.
Use `kit_shopfront` for food shop and small service bay. Use generic Polish categories or invented shop names.

## 7. Night and hours

Night check: no night photo (address searches yielded daylight or event coverage), family default

Family: residential grid, screens and shop glass

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| stairwells | court-facing stairs of 33 and 37/39 | predominantly warm, with occasional cool panes | domestic hours, fewer panes late | kit_stair_strip |
| lobby | entries at 33, 35 and 37/39 and the corner shop at 33 | warm amber | dusk to dawn at entries and gateways, evening at signed shops and bars | kit_lobby and M_PAVILION |
| letters | SKLEP at 33, Wileńska | warm cream | dusk to dawn | kit_edge_line and merged pixel lettering (M_LAMP) |

By day and in rain: Low sun catches the pale green corner. The loggia recesses remain darker, and their glazing takes on the cool sky in rain.

## 8. Detail level and budget

L2 triangle budget 3275. Facade build estimate 2055, including 197 for
the signed massing. An L2 budget exception covers the multiple street fronts.
The allowance covers window bars and sills, eave and base fields, entrance glass, fascia
lettering where present, and conservative counts of courtyard panes.

```sh
python3 -I tools/facade_budget.py loggia:40 casement:124 shopfront:7 panes:95 stair_strip:2:5 chimney:2 --base=603 --budget=3275
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| range-1 | mansard roof over wall ring | 23.9 × 14.4 m, top 23.8 m | Wileńska 33 corner | M_STONE | Five pale yellow-green levels with a deep stepped copper-green mansard. |
| range-2 | mansard roof over wall ring | 15.5 × 14.7 m, top 23.0 m | Wileńska 33 Konopacka return | M_STONE | Green roof bends back onto the side street. |
| range-3 | mansard roof over wall ring | 19.5 × 13.3 m, top 25.5 m | Wileńska 35 infill | M_STONE | Recessed red attic over the detached-looking intermediate street block. |
| range-4 | flat roof over wall ring | 48.0 × 14.2 m, top 23.0 m | Wileńska 37/39 frontage | M_STONE | Larger pale infill with nearly flat graphite roof and a red parapet line. |
| range-5 | flat roof over wall ring | 15.9 × 34.7 m, top 22.7 m | Wileńska 37/39 rear wing | M_STONE | Separate back-facing run leaves a broad rear court and low deck. |
| range-6 | flat roof over wall ring | 17.0 × 27.7 m, top 3.4 m | Wileńska 37/39 court deck | M_STONE | Low flat roof between the tall back wing and open planted yard. |
| street-bays | kit_tenement_window and kit_casements and kit_rhythm | 145 upper openings in the front plan | street faces in the rhythm table | M_PANE and M_STONE | Street grouping and setback floors |
| yard-panes | kit_panes, regular rows | allowance 57 panes | rear and court faces | M_PANE | Secondary elevations |
| ground-openings | kit_gateway and kit_shopfront and kit_lobby | 6 planned shop bays and 1 court passages | pavement or setback entries | M_PAVILION and M_STONE | Access and ground-floor use |
