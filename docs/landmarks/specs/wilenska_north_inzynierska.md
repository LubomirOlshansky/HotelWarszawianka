# Wileńska 9–13

## 1. Identity

Three dark tenement faces share a party-wall line but open onto separate courts. The small rear bar at no. 13 is much lower than the street house. [Street history and address photos](https://varsavianista.pl/index.php/2021/03/27/wilenska-przerwana-kariera-wielkomiejskiej-ulicy/).

## 2. Massing

3D check: refs/wilenska/3dtiles/wilenska_top.png 2026-12-04

Map survey `python3 -I tools/massing_parts.py 753,-2556,864,-2456 --heights`. Coordinates are game metres. Four or five storeys are about 13–16 m in modern flats. The higher pre-war eaves retain tall ground floors and older floor-to-floor heights.
The selected original outlines replace the underlying LoD2 runs and OSM shells. The street and
yard ranges use geometric plans, with courtyard space open between the ranges. The height scale
starts at 3.2 m per residential level and 3.7 m for office or school levels. Where courtyard walls
are hidden, the table uses the visible roof step and the map bands to judge their height.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| part at 753, -2486 | h 17.5 m (LoD2), 23 corners, 54 x 29 m, 1427 m2, LoD2 roof bands 21, 22 m | One of the other addressed N15 frontages or court wings. | not ours: separate mapped parcel |
| part at 755, -2516 | h 17.5 m (LoD2), 13 corners, 15 x 23 m, 319 m2, LoD2 roof bands 20, 22 m | Independent frontage or rear range beyond one of the selected parcels. | not ours: separate mapped parcel |
| part at 783, -2537 | h 17.5 m (LoD2), 5 corners, 23 x 15 m, 326 m2 | Independent frontage or rear range beyond one of the selected parcels. | not ours: separate mapped parcel |
| Wileńska 11 frontage (808, -2507) | h 17.5 m (LoD2), 10 corners, 44 x 29 m, 1272 m2, shared parent outline of 4 ranges, LoD2 roof bands 20, 22 m | Shallow black street ridge above four upper rows of exposed brick and the shop base. | fixed: eave 18.4 m, top 21.2 m |
| Wileńska 11 west yard wing | Inside the same outline at 808, -2507 | West arm alongside a narrow open court. | fixed: eave 16.7 m, top 19.0 m |
| Wileńska 11 east yard wing | Inside the same outline at 808, -2507 | Parallel narrow wing below the street ridge. | fixed: eave 17.3 m, top 19.4 m |
| Wileńska 11 rear crosswing | Inside the same outline at 808, -2507 | Low back range bridging the arms. | fixed: eave 15.3 m, top 17.5 m |
| Wileńska 13 west court wing (823, -2520) | h 17.5 m (LoD2), 14 corners, 30 x 6 m, 164 m2, LoD2 roof bands 20, 21 m | Narrow grey roof down the west party wall. | fixed: eave 17.9 m, top 19.9 m |
| Wileńska 13 east court wing (839, -2531) | h 17.5 m (LoD2), 13 corners, 30 x 8 m, 208 m2, LoD2 roof bands 20, 21 m | Long separate roof strip joins the corner yard. | fixed: eave 18.1 m, top 20.2 m |
| part at 853, -2537 | h 17.5 m (LoD2), 37 corners, 27 x 51 m, 880 m2, LoD2 roof bands 20, 22 m | One of the other addressed N15 frontages or court wings. | not ours: separate mapped parcel |
| Wileńska 9 frontage (785, -2493) | h 14.2 m (LoD2), 7 corners, 53 x 29 m, 1520 m2, shared parent outline of 4 ranges, LoD2 roof bands 17, 19 m | Four tall window rows above the shop line, dark shallow asphalt roof. | fixed: eave 16.3 m, top 18.6 m |
| Wileńska 9 west yard wing | Inside the same outline at 785, -2493 | Narrow range on the shared party-wall line beside the rear court. | fixed: eave 15.8 m, top 17.8 m |
| Wileńska 9 east yard wing | Inside the same outline at 785, -2493 | Parallel zinc-grey yard range. | fixed: eave 16.0 m, top 18.1 m |
| Wileńska 9 rear crosswing | Inside the same outline at 785, -2493 | Back roof bar and a substantially lower eave than the street range. | fixed: eave 14.9 m, top 16.9 m |
| Wileńska 13 street house (842, -2510) | h 14.2 m (LoD2), 15 corners, 29 x 15 m, 398 m2, LoD2 roof bands 19 m | Three ornate upper rows above the base, a broad dark roof and a brick party wall. | fixed: eave 17.8 m, top 20.2 m |
| part at 762, -2550 | h 7.6 m (LoD2), 7 corners, 25 x 15 m, 375 m2, LoD2 roof bands 9, 11 m | Independent frontage or rear range beyond one of the selected parcels. | not ours: separate mapped parcel |
| Wileńska 13 rear crosswing (821, -2539) | h 7.6 m (LoD2), 15 corners, 29 x 9 m, 208 m2, LoD2 roof bands 11, 12 m | Three lower levels across the rear of the court. | fixed: eave 9.8 m, top 11.6 m |

## 3. Facade

The daylight photo set is under `refs/wilenska/photos/`,
with Mapillary angles by intersection and the dated Fotopolska address views. The visible opening
groups below are the facade plan. The readable runs are taken from the address photos and the orbit faces. The tree-covered ends retain the spacing seen in the oblique views. Ground floors are separate from the upper rows.

| face | kit_rhythm widths | upper rows | pattern |
| --- | --- | --- | --- |
| 9, Wileńska | `[1, 1, 1, 1.2, 1, 1, 1, 1.2, 1, 1, 1]` | 4 | long brick elevation, shops below |
| 11, Wileńska | `[1, 1, 1.3, 1, 1, 1.3, 1, 1.3, 1, 1]` | 4 | exposed brick, stepped top band and three arches at the right end |
| 13, Wileńska | `[1, 1, 1, 1.15, 1, 1, 1.15, 1, 1, 1]` | 3 | arches in the top row, three iron balcony stacks |

Use `Bars.CROSS` on older frames and `Bars.MULLION` on replacement casements. On the pre-war
fronts, use `kit_tenement_window` with lintel or hood heads where the stone reads, and lean
`kit_casements` elsewhere. Add the photographed balcony stacks with `kit_balcony_run` or
recessed `kit_loggia` on the post-war and newer flats. Courtyard windows use simple panes.
Shade the eaves and shop glass with `kit_shade`.

Brick or plaster surrounds mark the dark gateways on 9, 11, 13.

The occupied bay carries the original game fascia **CHLEB** (Bread); the neighbouring shop signs remain plain colour fields.

The balcony stacks use bay numbers counted along each wall segment. 9, Wileńska (slab balconies on 3, 8); 11, Wileńska (slab balconies on 5); 13, Wileńska (slab balconies on 2, 5, 8).

Short, plain chimney stacks mark the pitched roof ranges listed in the massing notes.

## 4. Roof

Read the roof colours and divisions in refs/wilenska/3dtiles/wilenska_top.png. The eave and top of each bar are in
the Massing table. Dark roof planes are felt or worn grey sheet. The brighter roof planes
use zinc grey, muted tile or painted metal where indicated. Retain open courts and the
roof height changes at party walls. Short brick stacks mark the older roof ridges where visible.

## 5. Colour and material

Wall `#b4a08a`, accent `#56443d`, frames `#e7ded0`. Preserve the cream
plaster, warmer exposed brick and grey rear patches defined by the individual volumes.
Use M_STONE for walls and roofs and M_PANE for the upper windows. The lean frame and accent
stay visually distinct on the street elevation.

## 6. Ground

Follow the street grade at each parcel and the set-back sidewalk line on the south side of Wileńska.
Preserve the open courtyard floors. Use a dark `kit_gateway` surround at photographed court entrances
where the yard survey shows an accessible court. The yard run used baked OSM geometry and open
LoD2 footprint evidence. Historic covered passages require confirmation on the photos.
Use `kit_shopfront` for grocery and takeaway. Use generic Polish categories or invented shop names.

## 7. Night and hours

Night check: no night photo (address searches yielded daylight or event coverage), family default

Family: residential grid, screens and shop glass

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| stairwells | yard stairs of 9, 11 and 13 | predominantly warm, with occasional cool panes | domestic hours, fewer panes late | kit_stair_strip |
| lobby | gateway overlights at 9, 11 and 13, and the bakery glass at 11 | warm amber | dusk to dawn at entries and gateways, evening at signed shops and bars | kit_lobby, kit_crown_band and M_PAVILION |
| letters | CHLEB at 11, Wileńska | warm cream | dusk to dawn | kit_edge_line and merged pixel lettering (M_LAMP) |

By day and in rain: Low sun warms the terracotta frontage at 11 while the grey plaster at 13 stays quieter. The entrance and bakery glazing stand out in rain.

## 8. Detail level and budget

L2 triangle budget 3275. Facade build estimate 2904, including 398 for
the signed massing. An L2 budget exception covers the multiple street fronts.
The allowance covers window bars and sills, eave and base fields, entrance glass, fascia
lettering where present, and conservative counts of courtyard panes.

```sh
python3 -I tools/facade_budget.py balcony_run:12 casement:116 gateway:3 shopfront:6 tenement_window:13 panes:196 stair_strip:3:5 chimney:3 --base=1148 --budget=3275
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| range-1 | gable roof over wall ring | 28.7 × 14.5 m, top 18.6 m | Wileńska 9 frontage | M_STONE | Four tall window rows above the shop line, dark shallow asphalt roof. |
| range-2 | gable roof over wall ring | 8.0 × 27.7 m, top 17.8 m | Wileńska 9 west yard wing | M_STONE | Narrow range on the shared party-wall line beside the rear court. |
| range-3 | gable roof over wall ring | 7.1 × 27.7 m, top 18.1 m | Wileńska 9 east yard wing | M_STONE | Parallel zinc-grey yard range. |
| range-4 | gable roof over wall ring | 28.8 × 11.2 m, top 16.9 m | Wileńska 9 rear crosswing | M_STONE | Back roof bar and a substantially lower eave than the street range. |
| range-5 | gable roof over wall ring | 29.3 × 14.9 m, top 21.2 m | Wileńska 11 frontage | M_STONE | Shallow black street ridge above four upper rows of exposed brick and the shop base. |
| range-6 | gable roof over wall ring | 8.5 × 20.1 m, top 19.0 m | Wileńska 11 west yard wing | M_STONE | West arm alongside a narrow open court. |
| range-7 | gable roof over wall ring | 7.0 × 20.1 m, top 19.4 m | Wileńska 11 east yard wing | M_STONE | Parallel narrow wing below the street ridge. |
| range-8 | gable roof over wall ring | 29.4 × 8.4 m, top 17.5 m | Wileńska 11 rear crosswing | M_STONE | Low back range bridging the arms. |
| range-9 | gable roof over wall ring | 29.0 × 14.7 m, top 20.2 m | Wileńska 13 street house | M_STONE | Three ornate upper rows above the base, a broad dark roof and a brick party wall. |
| range-10 | gable roof over wall ring | 6.6 × 30.0 m, top 19.9 m | Wileńska 13 west court wing | M_STONE | Narrow grey roof down the west party wall. |
| range-11 | gable roof over wall ring | 7.3 × 30.1 m, top 20.2 m | Wileńska 13 east court wing | M_STONE | Long separate roof strip joins the corner yard. |
| range-12 | gable roof over wall ring | 28.6 × 8.8 m, top 11.6 m | Wileńska 13 rear crosswing | M_STONE | Three lower levels across the rear of the court. |
| street-bays | kit_tenement_window and kit_casements and kit_rhythm | 114 upper openings in the front plan | street faces in the rhythm table | M_PANE and M_STONE | Street grouping and setback floors |
| yard-panes | kit_panes, regular rows | allowance 117 panes | rear and court faces | M_PANE | Secondary elevations |
| ground-openings | kit_gateway and kit_shopfront and kit_lobby | 6 planned shop bays and 3 court passages | pavement or setback entries | M_PAVILION and M_STONE | Access and ground-floor use |
