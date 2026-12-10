# Wileńska 19–23

## 1. Identity

Two corner houses bracket a taller plain street house and a short crosswing. The larger mass turns into Inżynierska and the smaller turns into Zaokopowa. [Street history and address photos](https://varsavianista.pl/index.php/2021/03/27/wilenska-przerwana-kariera-wielkomiejskiej-ulicy/).

## 2. Massing

3D check: refs/wilenska_east/3dtiles/wilenska_east_top.png 2026-12-04

Map survey `python3 -I tools/massing_parts.py 886,-2623,974,-2538 --heights`. Coordinates are game metres. Four or five storeys are about 13–16 m in modern flats. The higher pre-war eaves retain tall ground floors and older floor-to-floor heights.
The selected original outlines replace the underlying LoD2 runs and OSM shells. The street and
yard ranges use geometric plans, with courtyard space open between the ranges. The height scale
starts at 3.2 m per residential level and 3.7 m for office or school levels. Where courtyard walls
are hidden, the table uses the visible roof step and the map bands to judge their height.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Wileńska 21 frontage (940, -2577) | h 17.5 m (LoD2), 20 corners, 17 x 29 m, 372 m2, LoD2 roof bands 20, 22 m | Five floors beneath the broad pale roof patch visible in the 3D capture. | fixed: pale deck at 19.7 m |
| Wileńska 19 frontage (913, -2561) | h 14.2 m (LoD2), 40 corners, 27 x 38 m, 616 m2, shared parent outline of 3 ranges, LoD2 roof bands 18, 19 m | Pale five-level corner and continuous charcoal roof band. | fixed: eave 16.1 m, top 18.4 m |
| Wileńska 19 Inżynierska return | Inside the same outline at 913, -2561 | Short corner return makes an L on the west side of the court. | fixed: eave 16.1 m, top 18.4 m |
| Wileńska 19 east court wing | Inside the same outline at 913, -2561 | Short inward wing leaves the court mouth open north. | fixed: eave 15.5 m, top 17.2 m |
| Wileńska 21–23 rear volume (936, -2596) | h 14.2 m (LoD2), 15 corners, 22 x 15 m, 194 m2, LoD2 roof bands 17, 18 m | Separate shorter grey court wing, with a slight north return. | fixed: eave 15.0 m, top 17.0 m |
| Wileńska 23 frontage (955, -2596) | h 14.2 m (LoD2), 17 corners, 38 x 20 m, 538 m2, shared parent outline of 2 ranges, LoD2 roof bands 17, 19 m | Four levels at Zaokopowa under a narrow grey street roof. | fixed: eave 16.1 m, top 18.4 m |
| Wileńska 23 street gable | Small projection of the corner outline | High shallow gable next to the clipped corner in the address photograph. | fixed: gable to 19.4 m |
| Wileńska 23 Zaokopowa wing | Inside the same outline at 955, -2596 | Roadside wing continues north and turns at the head of the court. | fixed: eave 16.3 m, top 18.4 m |
| part at 892, -2591 | h 7.6 m (LoD2), 13 corners, 59 x 19 m, 981 m2 | One of the other addressed N15 frontages or court wings. | not ours: separate mapped parcel |
| part at 904, -2573 | h 7.6 m (LoD2), 23 corners, 44 x 22 m, 749 m2, LoD2 roof bands 10 m | One of the other addressed N15 frontages or court wings. | not ours: separate mapped parcel |
| part at 918, -2618 | h 4.3 m (LoD2), 6 corners, 17 x 5 m, 74 m2, LoD2 roof bands 4 m | Low parking, service or yard structure away from the modelled ranges. | not ours: separate mapped parcel |

## 3. Facade

The daylight photo set is under `refs/wilenska/photos/`,
with Mapillary angles by intersection and the dated Fotopolska address views. The visible opening
groups below are the facade plan. The readable runs are taken from the address photos and the orbit faces. The tree-covered ends retain the spacing seen in the oblique views. Ground floors are separate from the upper rows.

| face | kit_rhythm widths | upper rows | pattern |
| --- | --- | --- | --- |
| 19, Wileńska | `[1, 1, 1, 1.1, 1, 1, 1, 1.2, 1]` | 4 | clipped corner, narrower end balcony |
| 19, Inżynierska | `[1, 1.2, 1, 1, -0.8, 1, 1]` | 4 | narrower masonry openings beside corner |
| 21, Wileńska | `[1, 1, 1.2, 1, 1.15, 1, 1.2, 1, 1]` | 4 | central court portal, late stucco rhythm |
| 23, Wileńska | `[1, 1, 1.15, 1, 1]` | 3 | short shop base and pale plaster |
| 23, Zaokopowa | `[1, 1, 1.1, 1, -0.7, 1, 1, 1]` | 3 | outer court return beside cross street |

Use `Bars.CROSS` on older frames and `Bars.MULLION` on replacement casements. On the pre-war
fronts, use `kit_tenement_window` with lintel or hood heads where the stone reads, and lean
`kit_casements` elsewhere. Add the photographed balcony stacks with `kit_balcony_run` or
recessed `kit_loggia` on the post-war and newer flats. Courtyard windows use simple panes.
Shade the eaves and shop glass with `kit_shade`.

Brick or plaster surrounds mark the dark gateways on 21, 23.

The occupied bay carries the original game fascia **CHLEB** (Bread); the neighbouring shop signs remain plain colour fields.

19, Inżynierska follows `[1, 1.2, 1, 1] / [-0.8, 1, 1]` across its separate wall segments.

23, Zaokopowa follows `[1, 1, 1.1] / [1, -0.7, 1, 1, 1]` across its separate wall segments.

The balcony stacks use bay numbers counted along each wall segment. 19, Wileńska (slab balconies on 3, 7); 19, Inżynierska (slab balconies on 2 / none); 21, Wileńska (slab balconies on 4, 7); 23, Wileńska (slab balconies on 4); 23, Zaokopowa (slab balconies on 1 / 3).

Short, plain chimney stacks mark the pitched roof ranges listed in the massing notes.

## 4. Roof

Read the roof colours and divisions in refs/wilenska_east/3dtiles/wilenska_east_top.png. The eave and top of each bar are in
the Massing table. Dark roof planes are felt or worn grey sheet. The brighter roof planes
use zinc grey, muted tile or painted metal where indicated. Retain open courts and the
roof height changes at party walls. Short brick stacks mark the older roof ridges where visible.

## 5. Colour and material

Wall `#c9bfa8`, accent `#6b5750`, frames `#eeebe1`. Preserve the cream
plaster, warmer exposed brick and grey rear patches defined by the individual volumes.
Use M_STONE for walls and roofs and M_PANE for the upper windows. The lean frame and accent
stay visually distinct on the street elevation.

## 6. Ground

Follow the street grade at each parcel and the set-back sidewalk line on the south side of Wileńska.
Preserve the open courtyard floors. Use a dark `kit_gateway` surround at photographed court entrances
where the yard survey shows an accessible court. The yard run used baked OSM geometry and open
LoD2 footprint evidence. Historic covered passages require confirmation on the photos.
Use `kit_shopfront` for bakery and groceries. Use generic Polish categories or invented shop names.

## 7. Night and hours

Night check: no night photo (address searches yielded daylight or event coverage), family default

Family: residential grid, screens and shop glass

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| stairwells | court-facing stairs of 19 and 21 | predominantly warm, with occasional cool panes | domestic hours, fewer panes late | kit_stair_strip |
| lobby | street entries at 19 and 23, gateway overlights at 21 and 23, and the bakery at 21 | warm amber | dusk to dawn at entries and gateways, evening at signed shops and bars | kit_lobby, kit_crown_band and M_PAVILION |
| letters | CHLEB at 21, Wileńska | warm cream | dusk to dawn | kit_edge_line and merged pixel lettering (M_LAMP) |

By day and in rain: The bevel of no. 19 takes the low sun first. In rain the darker shop base and taller windows reflect more sky than the deep courtyard entrances.

## 8. Detail level and budget

L2 triangle budget 3350. Facade build estimate 2792, including 304 for
the signed massing. An L2 budget exception covers the multiple street fronts.
The allowance covers window bars and sills, eave and base fields, entrance glass, fascia
lettering where present, and conservative counts of courtyard panes.

```sh
python3 -I tools/facade_budget.py balcony_run:16 casement:155 shopfront:7 gateway:2 panes:50 stair_strip:2:5 chimney:3 --base=1288 --budget=3350
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| range-1 | gable roof over wall ring | 35.7 × 13.1 m, top 18.4 m | Wileńska 19 frontage | M_STONE | Pale five-level corner and continuous charcoal roof band. |
| range-2 | gable roof over wall ring | 14.5 × 10.6 m, top 18.4 m | Wileńska 19 Inżynierska return | M_STONE | Short corner return makes an L on the west side of the court. |
| range-3 | gable roof over wall ring | 7.3 × 10.3 m, top 17.2 m | Wileńska 19 east court wing | M_STONE | Short inward wing leaves the court mouth open north. |
| range-4 | flat roof over wall ring | 30.0 × 14.6 m, top 19.7 m | Wileńska 21 frontage | M_STONE | Five floors beneath the broad pale roof patch visible in the 3D capture. |
| range-5 | gable roof over wall ring | 20.0 × 13.9 m, top 18.4 m | Wileńska 23 frontage | M_STONE | Four levels at Zaokopowa under a narrow grey street roof. |
| range-6 | gable roof over wall ring | 20.2 × 22.8 m, top 18.4 m | Wileńska 23 Zaokopowa wing | M_STONE | Roadside wing continues north and turns at the head of the court. |
| range-7 | gable roof over wall ring | 15.2 × 23.3 m, top 17.0 m | Wileńska 21–23 rear volume | M_STONE | Separate shorter grey court wing, with a slight north return. |
| corner-gable | pitched wall projection | 2.2 × 3.2 m, top 19.4 m | Wileńska 23 street corner | M_STONE | Gable above the clipped corner |
| street-bays | kit_tenement_window and kit_casements and kit_rhythm | 132 upper openings in the front plan | street faces in the rhythm table | M_PANE and M_STONE | Street grouping and setback floors |
| yard-panes | kit_panes, regular rows | allowance 90 panes | rear and court faces | M_PANE | Secondary elevations |
| ground-openings | kit_gateway and kit_shopfront and kit_lobby | 8 planned shop bays and 2 court passages | pavement or setback entries | M_PAVILION and M_STONE | Access and ground-floor use |
