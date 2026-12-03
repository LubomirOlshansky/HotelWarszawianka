# Ministerstwo Aktywów Państwowych

This spec describes the earlier `aktywa` build. The current model is
documented in [min_aktywow.md](min_aktywow.md).

## 1. Identity

The post-war government offices at Krucza 36 / Wspólna 6 wrap a long,
open-air courtyard. The dense pale stone window grid and granite base follow
the tree-lined Krucza frontage. At Wspólna, two projecting ends frame a
recessed entrance. The charcoal roof steps up to a low attic ring, picked out
by muted salmon-pink coping around the street perimeter and courtyard.
[Ministry contact page](https://www.gov.pl/web/aktywa-panstwowe/dane-kontaktowe)

## 2. Massing

3D check: refs/map41/3dtiles/map41_top.png 2026-11-30

Map survey `python3 -I tools/massing_parts.py -455,550,-301,728 --heights`.
Use the named outline in `centrum.json`, vertex mean (-379.95, 614.18).
The model follows the principal wall lines of the outline. Local u goes east
along Żurawia from (-418.8, 582.2), local v south along Krucza.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Ministerstwo Aktywów Państwowych at (-380, 614) | 24.1 m tag, 87 corners, 56 × 80 m, 4,230 m². LoD2 bands 27 m (1,074 m²) and 29 m (1,786 m²) | Four ranges around one court. Seven levels to the outer coping, including the taller base, and a short eighth level behind it | fixed: simplify the shallow pier offsets and retain both 4.5 m south returns and both 1.6 m north returns |
| Ministry south range on Wspólna | Inside the named outline; middle steps in 4.5 m | The recessed centre sits between two higher-looking end pavilions at the same coping height | match: retain the recess and both end pavilions inside the ministry ring |
| Courtyard | Filled in OSM; rectangular clearance in LoD2 | A narrow long court runs through both roof heights to the paved floor | fixed: 27 × 49 m open court with masonry and punched windows on all four walls |
| Setback attic ring | Higher LoD2 band near 29 m | Low windowed attic at the inner edge of the street-side terrace, with plant on its north bar | fixed: outer deck at 26.5 m, attic at 29.1 m; set its street edges in 3 m |
| East service strip | No separate service range in the named outline | Low edge and red-paved drive against the east range, separated from the white complex by a lane | fixed: low terracotta service deck with a recessed section beside the open lane |
| Part at (-373, 679) | 24.1 m tag, 19 corners, 56 × 15 m, 660 m². LoD2 28 m over 631 m² | White bar south of the Wspólna carriageway, joined to the hotel block | not ours: the Mercure's north wing across Wspólna |
| Parts at (-370, 719), (-338, 714), (-349, 698) | Hotel parts with 37.3/24.1/4.3 m tags and LoD2 levels near 46/29/5 m | Tall hotel bar, far wing and low inner range south of the street | not ours: Mercure complex |
| Parts at (-441, 724), (-447, 726), (-307, 709) | 27.4/4.3/4.3 m tags; low LoD2 surfaces near 1/4/4 m | Small structures and map fragments across the street | not ours: separate plots south of Wspólna |
| Part at (-315, 654) | 3.0 m tag, 5 corners, 13 m², OSM only | Detached small feature beyond the southeast drive apron | not ours: separate map feature outside the office ring |
| East and opposite street blocks | Separate mapped plots across the lane, Żurawia and Krucza | White-roof agriculture complex east and pale MDM-era blocks across the north and west streets | not ours: surrounding blocks |

## 3. Facade

Main tiers are six office rows over the taller granite ground floor.
Use the shallow relief of the real window grid, a darker reveal and lighter
sashes. Reserve stronger mullions for the lower driving-height row. Long
sides have two heavier break piers. The lower court and service elevations
use lean panes, and the eighth storey has smaller windows in grey walls.

| Face | `kit_rhythm` (1 is the regular bay, negative widths are gaps) |
| --- | --- |
| Krucza | Three groups of seven `[1,1,1,1,1,1,1]` separated by `-0.45` |
| Wspólna | Four `[1,1,1,1]` at each end and eight `[1,1,1,1,1,1,1,1]` in the recessed centre |
| Żurawia | Four at each end and eight across the raised middle, `[1,1,1,1]`, `[1,1,1,1,1,1,1,1]`, `[1,1,1,1]` |
| East | Three groups of seven `[1,1,1,1,1,1,1]` separated by `-0.45` |
| Court and attic | Plain punched rows, on the court 11 bays to each long wall and seven to each end |

## 4. Roof

In `refs/map41/3dtiles/map41_top.png` the roofs are dark graphite membrane,
with salmon-pink flashings at the outer and courtyard edges. A compact
north-east plant room and grouped shallow vents over the north wing are the
prominent rooftop equipment. Both roof levels preserve the open court.

## 5. Colour and material

Pale warm-grey stone `#c5bfb1`, deeper taupe granite `#82796f`, and light
grey-ivory frames `#e5e4da`. Glass is subdued slate `#5d6d77`, roof
`#484950`, and coping muted red-pink `#c8807b`. Use shared M_STONE, M_PANE
and M_PAVILION codes in one site mesh.

## 6. Ground

Use the actual pavement grade at Krucza. Pair its framed doorway with the
recessed, glazed public entrance on Wspólna, which carries a canopy, red
plaques and a wall-mounted Polish flag. The public entrance location is confirmed by the ministry. Keep car
collision within the solid ranges around the court and around the low service
edge, leaving the drive and entrance approaches clear.
[Ministry site description](https://www.gov.pl/attachment/11f1fc06-57b6-4541-9fa0-24c2c5be117a)

## 7. Night and hours

Night check: no night photo (searches in Polish and English returned daylight or unrelated views), family default

Family: office tower

Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | Public entrance in the recessed Wspólna front | Warm amber behind clear grey glazing | all night | `kit_lobby` |
| lobby | Krucza entrance in the granite plinth | Warm amber behind clear grey glazing | all night | `kit_lobby` |

By day and in rain: Low sun warms the western masonry and the west-facing
slate glass takes the sky colour. Wet paving catches the overcast sky and
the street lamps. The lobby glass stays warm against the darker foot of
the building.

## 8. Detail level and budget

L2, triangle budget 3000. The pre-build upper estimate is 2,874 triangles,
rounded to the L2 ceiling. Dressed casements concentrate on the lower Krucza
and Wspólna frontage, with spare roof and entry detail in the base allowance.

```sh
python3 -I tools/facade_budget.py casement:192 casement_dressed:22 panes:525 lesenes:1:40 shade:10 canopy:2 --base=280 --budget=3000
```

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| shell | Four ranges and open inner walls | 56 × 80 m to 26.5 m | Named outline | M_STONE pale stone and granite | Recessed north and south centres, clear court |
| roof | Flat decks, stepped attic, flashing and box plant | 26.5 and 29.1 m | Both rings, plant on north bar | Charcoal and red-pink M_STONE | Double roof line visible from the helicopter |
| street | `kit_rhythm`, `kit_casements`, `kit_lesenes`, `kit_shade` | Seven levels to the eave | Krucza and Wspólna | M_STONE and M_PANE | Tight grid and shaded sashes |
| court | `kit_panes` | Six office rows plus attic | All four inner walls | M_STONE and M_PANE | Inner office elevations |
| entry | `kit_canopy`, `kit_lobby` and stone portals | Ground storey | Wspólna and Krucza | M_STONE and M_PAVILION | Readable thresholds |
| service | Low paved deck with a notch | 5.7 m wide, 0.8 m above the side lane | East alongside the tall range | Muted brick and grey M_STONE | Service strip beside the open drive |
