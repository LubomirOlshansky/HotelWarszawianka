# Wisełka

## 1. Identity

The hostel at Wał Miedzeszyński 391 sits below the Łazienkowski interchange on the Praga bank. The two-storey roadside bar has a long dark window ribbon over a pale base, a low roof rim and a pair of squat rooftop housings. A one-storey wing turns into the trees behind the north end. The address is the named `Wisełka` map outline, east of the river from the other Row 97 site. [Wisełka lodging listing](https://e-nocleg.pl/nocleg,wiselka,h.html)

## 2. Massing

3D check: refs/wiselka/3dtiles/wiselka_top.png 2026-12-01

The local render log dates the captures to 2026-12-04. The map survey uses `python3 -I tools/massing_parts.py 2015,870,2160,1006 --heights`. Use the named 18-point outline for replacement and collision. The LoD2 run's box centre is at (2086.02, 933.61), inside that outline. The first two OSM points set the northwest-to-southeast axis along the ramp. The plan goes southwest into the garden from this axis.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Wisełka roadside bar at (2082, 937), outline centroid | Named 18-corner L, 36 × 32 m and 621 m² overall, h 7.6 m. High LoD2 band about 8 m over 399 m² | Two rows, ground casements and upper glazing, at roughly 2 × 3.2 m plus roof allowance. Long pale-grey bar with a flat-looking, charcoal-grey roof inside a pale rim. It deepens toward the garden over the first 12 m from the northwest end | fixed: 34.2 × 10.0 m street bar with a 4.2 m rear step, shallow roof to 7.75 m inside a 7.95 m rim |
| Wisełka garden wing | Low LoD2 band about 4 m over 222 m² within the same outline | One-storey wing, about 3.2 m plus roof and plinth, joins the deep end of the bar then reaches southwest. Grey deck and staggered bays along the southeast side, partly under trees | fixed: model it separately as a 4.2 m flat-cap wing, with the five mapped shallow offsets on its garden side |
| Upper roof housings | LoD2 small roof hotspot around local (u 2.7, v 9.7) to about 8.5 m. Other objects are below the grid's area cutoff | Two light, square rooftop housings toward the northwest end, with the larger farther in. The remaining roof fixtures are small vents | match: retain the two housings as low grey-white boxes and reserve the smaller vents for the roof detail pass |
| Part at (2127, 980) | Six corners, 12 × 9 m and 108 m², h 7.6 m, LoD2 about 8 m | One large reddish pitched roof farther southeast at the road edge, through the trees | not ours: separately modelled in LoD2, beyond the hotel garden |
| Part at (2146, 992) | Four corners, 13 × 6 m and 73 m², h 5.0 m, OSM only | Low part among the buildings farther southeast, roof largely screened at the edge of the orbits | not ours: beyond the red-roofed neighbour |
| Part at (2140, 1001) | Five corners, 16 × 15 m and 227 m², h 4.3 m, OSM only | Low outbuilding or structure within the trees beyond the hotel and road bend | not ours: separate southeast compound |
| Part at (2149, 985) | Four corners, 5 × 3 m and 15 m², h 3.0 m, OSM only | Small roof or service volume at the edge of the tree cover southeast of the hostel | not ours: separate compound |
| Part at (2153, 990) | Four corners, 6 × 3 m and 16 m², h 3.0 m, OSM only | Small screened service footprint farther along the road | not ours: separate compound |
| Part at (2141, 978) | Four corners, 8 × 5 m and 43 m², h 2.6 m, OSM only | Small partly screened roadside structure near the red roof | not ours: belongs to the southeast neighbour's context |
| Łazienkowski interchange | Existing road and bridge geometry outside the hotel outline | Green-edged ramp immediately northeast of the long bar, above two levels of road | not ours: retain the ramp, retaining structures and open space between the road and the hostel |

## 3. Facade

The northeast face toward the ramp has two layers. The upper floor uses a charcoal frame and dark warm-grey spandrel under a single near-continuous strip of glazing. The 180° and 270° views show roughly 24 slim panes. Use `kit_rhythm` with two runs of twelve equal units inside the outer end piers, carried by `kit_ribbon`. On the ground floor keep the seven paired casement groups. Read from the southeast end, use `[1, 1, -0.55, 1, 1, 1, 1, -0.45, 1]` with 0.14 m charcoal mullions that read at driving zoom. The negative widths reserve wall where the observed windows skip a bay. Shade the head of the band, and let the ground-floor wall remain the lighter field.

The northwest arrival end has two small upper openings and one recessed dark entry below. Use `[-0.5, 1, 1, -1.5]` on the upper row and `[-1, 1, -0.5]` at the threshold. A short shelter and the lit plaque mark that approach. The southeast end is blind `[-1]` where the flat wall shows behind the trees. The southwest garden wing has one casement centred on each of its five stepping wall panels. The sheltered return uses three plain panes as an approximation where branches cover the openings.

## 4. Roof

The top and 180° views show slate-grey membrane across the high bar, a light coping and two square vent housings, then three small vents farther southeast. The LoD2 section resolves a shallow longitudinal ridge about 0.6 m above the road-side deck edge. Set it 5.35 m from the street side, below the 0.38 m coping. Keep the first two housings near local (2.7, 9.7) and (7.4, 6.4). Three low vents follow along the street axis. The garden wing has a cool dark-grey flat deck, with a small area of pale flashing near the join. Tree cover hides some of that roof from low angles.

## 5. Colour and material

Use warm-grey plaster `#cccac2` for the wall, muted brown `#746158` for the upper panel accent and charcoal `#3c454d` for the frames. The upper membrane is `#606873`, the lower deck `#50575d` and the coping light grey `#a9a89f`. Keep the two vent housings light concrete. Use `M_STONE` for the shells and roofs, `M_PANE` for ribbon glass and casements, and `M_PAVILION` for the entrance glass.

## 6. Ground

Put collision on the L's exterior. Leave the narrow road-side garden and the northwest approach clear. The entrance sits low under a short shelter, below the elevation of the ramp. The later plaque reads `NAD WISŁĄ` in original lettering, without reproducing a business logo.

## 7. Night and hours

Night check: no night photo (the available night views show the interchange and hide the hostel), family default

Family: residential grid, neon and letters

Profile: hotel_grid

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | Northwest garden-side entry under the shelter | Warm cream `#c5a879` | All night | `kit_lobby` |
| letters | Small plaque above the northwest entry | Warm white `#e0c99b` | All night | `kit_letters` with `M_LAMP` |

The `hotel_grid` profile lights the roadside ribbon and casements, the northwest upper openings and the garden wing in pale warm tones by room. The lit rooms thin out late.

By day and in rain: Morning sun catches the ramp-facing parapet and pale base. The window band reflects the bright sky in daylight and the lobby and sign catch the wet approach after dusk. The plain roof rim stays dim at night.

## 8. Detail level and budget

L1 triangle budget 850. Pre-build estimate 780, including the split shell, roof rim, major housings, facade, roof detail and entrance. The Phase 1 gate is the massing turntable and top-first reference comparison. The Phase 2 driving-zoom sheet resolves the light schedule and the shaded openings.

```sh
python3 -I tools/facade_budget.py ribbon:2:12 casement_dressed:27 panes:12 shopfront:2 shade:5 canopy:1 chimney:5 letters:1:36 --base=200 --budget=850
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| bar | Stepped prism with a shallow ridge behind a coping | 34.2 × 10.0 m street bar with 4.2 m rear step and 7.95 m rim | Along the Wał Miedzeszyński ramp | `M_STONE` pale plaster and grey membrane | Broad two-storey mass |
| wing | Stepped flat-top prism | About 18 × 12 m beyond the upper roof, 4.2 m high | Southwest from the north half of the bar | `M_STONE` pale plaster and dark-grey membrane | Low garden wing |
| vent_housings | Two squat service boxes and three minor vents | Larger boxes about 1.5 m wide | Northwest end of the upper deck | `M_STONE` light concrete | Two roof accents above the tree line |
| road_bays | Two ribbon groups and seven paired casement axes | Two floors, 24 upper panes | Northeast street face | `M_STONE` brown-grey accent and `M_PANE` | Dark upper window band over pale base |
| entry | Glazed entry with canopy and lit plaque | One ground-floor opening | Northwest approach | `M_PAVILION`, `M_LAMP` and `M_STONE` | Warm arrival under the trees |
