# Wileńska south, nos. 2–6A

## 1. Identity

A detached hipped railway-side house and two plain narrow post-war slabs face the older northern street wall across lawns. [Street history and address photos](https://varsavianista.pl/index.php/2021/03/27/wilenska-przerwana-kariera-wielkomiejskiej-ulicy/).

## 2. Massing

3D check: refs/wilenska/3dtiles/wilenska_top.png 2026-12-04

Map survey `python3 -I tools/massing_parts.py 878,-2555,1018,-2464 --heights`. Coordinates are game metres. Four or five storeys are about 13–16 m in modern flats. The higher pre-war eaves retain tall ground floors and older floor-to-floor heights.
The selected original outlines replace the underlying LoD2 runs and OSM shells. The street and
yard ranges use geometric plans, with courtyard space open between the ranges. The height scale
starts at 3.2 m per residential level and 3.7 m for office or school levels. Where courtyard walls
are hidden, the table uses the visible roof step and the map bands to judge their height.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Wileńska 2 railway-side house (893, -2481) | h 17.5 m (LoD2), 8 corners, 23 x 16 m, 328 m2 | Detached four-level sandy house with a green-grey hip north of the parallel wing. | fixed: eave 15.1 m, top 18.6 m |
| Wileńska 6 short-end flat block (956, -2510) | h 14.2 m (LoD2), 6 corners, 51 x 12 m, 614 m2 | Five-level narrow slab set perpendicular to Wileńska with a flat charcoal deck. | fixed: eave 16.2 m, top 16.2 m |
| Wileńska 6A parallel flat block (994, -2527) | h 14.2 m (LoD2), 4 corners, 51 x 12 m, 601 m2 | Second parallel five-level flat-roof slab behind the same green verge. | fixed: eave 16.2 m, top 16.2 m |
| part at 941, -2469 | h 4.3 m (LoD2), 8 corners, 18 x 11 m, 184 m2, LoD2 roof bands 8 m | Low parking, service or yard structure away from the modelled ranges. | not ours: separate mapped parcel |
| part at 931, -2499 | h 4.0 m (OSM tag only), 4 corners, 5 x 3 m, 13 m2 | Low parking, service or yard structure away from the modelled ranges. | not ours: separate mapped parcel |

## 3. Facade

The daylight photo set is under `refs/wilenska/photos/`,
with Mapillary angles by intersection and the dated Fotopolska address views. The visible opening
groups below are the facade plan. The readable runs are taken from the address photos and the orbit faces. The tree-covered ends retain the spacing seen in the oblique views. Ground floors are separate from the upper rows.

| face | kit_rhythm widths | upper rows | pattern |
| --- | --- | --- | --- |
| 2, Wileńska | `[1.1, 1.0, 1.3, 1.0, 1.1]` | 3 | short sandy facade with stone base and tall lower windows |
| 6, Wileńska head | `[1, 1, -0.75, 1, 1]` | 4 | short end across green setback |
| 6A, Wileńska head | `[1, 1, -0.75, 1, 1]` | 4 | plain end of matching panel slab |
| 6, west long side | `[1, 1.4, 1, 1, -0.8, 1, 1.4, 1, 1, 1, 1.4, 1]` | 4 | regular flat stacks, tall stair bay |
| 6A, east long side | `[1, 1, 1.4, 1, 1, -0.8, 1, 1.4, 1, 1, 1.4, 1]` | 4 | complementary long facade |

Use `Bars.CROSS` on older frames and `Bars.MULLION` on replacement casements. On the pre-war
fronts, use `kit_tenement_window` with lintel or hood heads where the stone reads, and lean
`kit_casements` elsewhere. Add the photographed balcony stacks with `kit_balcony_run` or
recessed `kit_loggia` on the post-war and newer flats. Courtyard windows use simple panes.
Shade the eaves and shop glass with `kit_shade`.

The balcony stacks use bay numbers counted along each wall segment. 6, west long side (slab balconies on 2, 6, 10); 6A, east long side (slab balconies on 3, 7, 10).

Short, plain chimney stacks mark the pitched roof ranges listed in the massing notes.

## 4. Roof

Read the roof colours and divisions in refs/wilenska/3dtiles/wilenska_top.png. The eave and top of each bar are in
the Massing table. Dark roof planes are felt or worn grey sheet. The brighter roof planes
use zinc grey, muted tile or painted metal where indicated. Retain open courts and the
roof height changes at party walls. Short brick stacks mark the older roof ridges where visible.

## 5. Colour and material

Wall `#c9bfa8`, accent `#77746b`, frames `#f0ece2`. Preserve the cream
plaster, warmer exposed brick and grey rear patches defined by the individual volumes.
Use M_STONE for walls and roofs and M_PANE for the upper windows. The lean frame and accent
stay visually distinct on the street elevation.

## 6. Ground

Follow the street grade at each parcel and the set-back sidewalk line on the south side of Wileńska.
Preserve the open courtyard floors. Use a dark `kit_gateway` surround at photographed court entrances
where the yard survey shows an accessible court. The yard run used baked OSM geometry and open
LoD2 footprint evidence. Historic covered passages require confirmation on the photos.
Use `kit_shopfront` for service entrance. Use generic Polish categories or invented shop names.

## 7. Night and hours

Night check: no night photo (address searches yielded daylight or event coverage), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| stairwells | the railway-side house and the long slab faces | predominantly warm, with occasional cool panes | domestic hours, fewer panes late | kit_stair_strip |
| lobby | entries at 2, 6 and 6A | warm amber | dusk to dawn | kit_lobby and M_PAVILION |

By day and in rain: The garden-side hip and the pale long slab faces take the low sun. Rain cools the glazing around the warm doors.

## 8. Detail level and budget

L2 triangle budget 2450. Facade build estimate 2268, including 74 for
the signed massing.
The allowance covers window bars and sills, eave and base fields, entrance glass, fascia
lettering where present, and conservative counts of courtyard panes.

```sh
python3 -I tools/facade_budget.py balcony_run:12 tenement_window:5 casement:163 stair_strip:5:5 panes:166 chimney:1 --base=546 --budget=2450
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| range-1 | hip roof over wall ring | 16.3 × 22.7 m, top 18.6 m | Wileńska 2 railway-side house | M_STONE | Detached four-level sandy house with a green-grey hip north of the parallel wing. |
| range-2 | flat roof over wall ring | 12.1 × 51.2 m, top 16.2 m | Wileńska 6 short-end flat block | M_STONE | Five-level narrow slab set perpendicular to Wileńska with a flat charcoal deck. |
| range-3 | flat roof over wall ring | 11.9 × 51.2 m, top 16.2 m | Wileńska 6A parallel flat block | M_STONE | Second parallel five-level flat-roof slab behind the same green verge. |
| street-bays | kit_casements and kit_rhythm | 135 upper openings in the front plan | street faces in the rhythm table | M_PANE and M_STONE | Street grouping and setback floors |
| yard-panes | kit_panes, regular rows | allowance 84 panes | rear and court faces | M_PANE | Secondary elevations |
| ground-openings | kit_shopfront and kit_lobby | 0 planned shop bays and 0 court passages | pavement or setback entries | M_PAVILION and M_STONE | Access and ground-floor use |
