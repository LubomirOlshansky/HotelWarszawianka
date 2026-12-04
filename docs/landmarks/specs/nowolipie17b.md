# Nowolipie 17B

## 1. Identity

The long postwar apartment slab behind the Muranów pavilions has
five storeys in pale beige render, paired windows and a flat grey
roof. Four cross-shaped stair and ventilation groups mark the roof.
The address is listed in the Muranów Południowy heritage decision.
[Heritage decision, attachment 2](https://bip.mwkz.pl/uploads/images/obwieszczenia/2023.12.20/DECYZJA%20%20154.2023%20z%20dn.%2020.12.2023.pdf#page=11)

## 2. Massing

3D check: refs/zaglebie_pav/3dtiles/zaglebie_pav_top.png 2026-12-03

Map measurements use `python3 -I tools/massing_parts.py -2130,-1060,-2040,-950 --heights`.
The long elevation parallel to the avenue is approximately 69 m.
The rear end bays project slightly beyond the main wall.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Residential slab and end shoulders | 1421. 24 corners, about 72 × 12 m, 751 m², tagged 14.2 m. LoD2 main roof level about 15 m | Five storeys counted from the end and rear views. Four upper rows show above the terrace on the avenue face. Flat roof with a narrow light edge | match the OSM height at 14.2 m and retain the end setbacks |
| Stair and vent heads | Included in LoD2 roof, no separate OSM outlines | Four roughly evenly spaced cross-shaped groups with smaller capped rises | fixed with four low crosses about 4 m across and eight small vent stubs |
| Pavilion row and terrace | 7127–7140, tagged 7.6 m | Single-storey green roofs and low charcoal terrace to the southwest | not ours, built separately as `zaglebie_row` |
| Nowolipie corner | 1427. LoD2 roof about 10 m | Terracotta roof north of the slab | not ours, keep the city building |
| East slab | 1429. 73 × 12 m, LoD2 roof about 16 m | Second parallel block beyond the trees | not ours, keep the city building |
| Solidarności corner | 1279. LoD2 roof about 24 m | Taller pale corner block abuts the south end | not ours, keep the city building |
| Small adjacent volumes | 6990 and 10099, tagged 4.3 m | Neighbouring low service outlines | not ours, leave their city treatment in place |

## 3. Facade

On the avenue face read sixteen openings in eight pairs. Use
`kit_rhythm` with the seven interior repetitions of
`[1, 1, -0.64]` followed by the last `[1, 1]`. There are five
rows at about 2.65 m spacing. Use ivory casements with a mullion,
a slim sill and a dark reveal. Keep the end walls mostly blank,
with a narrow offset window axis, and avoid adding balcony
stacks to the avenue face. On the garden elevation set the
simpler panes between the four stair axes. Glazed entrances sit
below the stair strips and simple canopies.

## 4. Roof

Build one continuous grey cap with a shallow pale edge and four
dark grey cross-shaped stair and vent heads. Low secondary caps
and small stubs break each cross against the flat roof.

## 5. Colour and material

Use beige render `#d8ccb2`, taupe plinth `#939087` and ivory
frames `#eeeadf`. The roof is cool grey `#6a727c` with darker
grey heads. Use shared stone and pane codes.

## 6. Ground

Carry the mapped footprint to the terrain, with the plinth linking
its minor grade changes. Use the mapped outline for collisions and
leave the planted courtyard between the parallel flats open.

## 7. Night and hours

Night check: no night photo (no address-specific night exterior surfaced and the street query had zero facing images), family default

Family: residential grid

Profile: flats_warm
The five residential rows use `kit_flat` to group domestic window lights by flat. The warm panes thin out after midnight.

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| stairwells | Four courtyard stair axes | Pale warm | Scattered through the night | kit_stair_strip |
| lobby | Four entrance leaves below the stairs | Warm amber | Dusk to dawn | kit_lobby |

By day and in rain: Sunset warms the avenue-side render. In rain the grey roof reads darker and a few warm flats and entrance panes stand out from the walls.

## 8. Detail level and budget

L2 triangle budget 2250. The pre-build estimate was 2058 triangles,
including a massing and roof-head allowance.

```sh
python3 -I tools/facade_budget.py casement_dressed:108 panes:105 stair_strip:4:4 canopy:4 shade:5 chimney:8 --base=350 --budget=2250
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| shell | Stepped slab | 72 × 12 m, 14.2 m high | Outline 1421 | M_STONE | Beige five-storey block |
| avenue | Paired casement grid | 16 openings on each of five rows | Southwest long face | M_STONE and M_PANE | Paired white frames and slim sills |
| garden | Repeated panes and four stair strips | Five levels | Northeast long face | M_PANE and M_PAVILION | Glazed residential entrances |
| roof | Flat slab with cross-shaped rises | Four low groups above the roof | Along the roof centre | M_STONE | Grey cap and vent heads |
