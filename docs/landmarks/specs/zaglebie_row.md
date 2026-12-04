# Zagłębie Kebabowe

## 1. Identity

A low row of green metal roofs on the east side of Al. Jana Pawła II.
Seven narrow pitched roofs follow a wider compound at the Nowolipie
end. Maroon shopfronts and awnings face the parking bays. A charcoal
terrace roof with pale rooflights fills the strip behind the shops.

## 2. Massing

3D check: refs/zaglebie_pav/3dtiles/zaglebie_pav_top.png 2026-12-03

Map measurements use `python3 -I tools/massing_parts.py -2130,-1060,-2040,-950 --heights`.
The shop line follows the mapped frontage from (−2119.5, −1028.4) in
direction (0.472, 0.882). The OSM partitions also cover the passages
and the rear terrace. Count roofs separately from tenants.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Nowolipie compound | 7127–7130. Four retail partitions, all 7.6 m | Approximately 22 m wide, with a turned north end, a long rear ridge and shorter green roof sections facing the avenue | fixed as a single-storey compound, 4.2 m at its highest ridge |
| Seven pitched pavilions | 7130–7140. Retail partitions 5–10 m wide, 7.6 m high and about 18 m deep | Seven separate pitches. First about 4 m wide, then about 5.7, 6.1, 6.0, 6.0, 6.0 and 6.3 m. Roof depth roughly 11–12 m | fixed with 3.5–4.4 m ridges and low links at the intervening storefronts |
| Covered seating | Rear 5–7 m of the retail outlines | Continuous dark flat roof from the pavilions back to 17B, with groups of square rooflights | fixed as a stepped 2.65 m terrace roof |
| Nowolipie 17B | 1421. Apartments, tagged 14.2 m, LoD2 roof about 15 m | Five-storey slab behind the shops | not ours, built separately as `nowolipie17b` |
| Nowolipie corner | 1427. 48 × 12 m, LoD2 roof about 10 m | Two-storey corner house with a red pitched roof | not ours, keep the city building |
| East slab | 1429. LoD2 roof about 16 m | Second flat-roofed slab across the courtyard | not ours, keep the city building |
| Solidarności corner | 1279. LoD2 roof about 24 m | Tall pale corner block immediately south | not ours, keep the city building |
| Small south and east parts | 6990 and 10099. Tagged 4.3 m | Small adjacent mapped parts outside the retail run | not ours, leave their city treatment in place |

## 3. Facade

Read north to south. At the corner a narrow return leads to two wider
glazed shop groups. The seven pitched bays have relative roof widths
`[4.0, 5.7, 6.1, 6.0, 6.0, 6.0, 6.3]` m. In between, short lower
fronts follow the same wall line. Align the five game doors and three
sign anchors with this continuous frontage. Use one door leaf beside a
broad display window split by a slim mullion. Vary the dark fascia
boards and sloping awnings slightly from one shop to the next.

## 4. Roof

Run the narrow green ridges inland with short clipped ends. Show
standing seams across the slopes and break the north silhouette with
a crosswise wing and a mix of green pitches. Behind these, the
terrace steps back and its grey rooflights group in pairs and fours.

## 5. Colour and material

The three facade colours are maroon wall `#663137`, oxblood
awning `#8c4347` and charcoal frame `#292824`. Muted sage green
`#71917d` marks the standing-seam roofs and `#363937` the terrace.
Use existing stone, glazing and lamp codes.

## 6. Ground

Keep the glass on the mapped line and the awnings overhead. The
pavement to the heads of the parking bays is at least 3 m in the
top view. The five quest anchors remain about 1.5 m out from the
wall. The terrace stops before the adjacent buildings.

## 7. Night and hours

Night check: no night photo (nearby Mapillary captures are too oblique and exterior web images returned HTTP 403), family default

Family: screens and shop glass, neon and letters

Profile: retail_podium

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | Doors and display panes facing Jana Pawła II | Pale warm | Dusk and evening | kit_shopfront with kit_night |
| edges | Under the street awnings | Warm white | Dusk to dawn | kit_edge_line |
| letters | Eight existing store fascias | Existing venue colours | Dusk to dawn | storefronts.gd VENUES |

By day and in rain: Low sun catches the green ridges and striped light from the seams. At night the awning strips and warm shop panes give the pavement a bright edge under the coloured letters.

## 8. Detail level and budget

L2 triangle budget 850. The pre-build estimate was 764 triangles
including roof seams, terrace rooflights, linked fronts and lamp strips.

```sh
python3 -I tools/facade_budget.py shopfront:12 shade:12 --base=620 --budget=850
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| corner | Joined one-storey wings | About 22 m across, 4.2 m at ridge | Nowolipie end | M_STONE | Broken silhouette with intersecting roof axes |
| row | Seven pitched roofs with clipped ends | About 4–6.3 m wide, 11–12 m deep | Along the avenue | M_STONE | Sage metal seams and dark joints |
| terrace | Stepped flat roof and square rooflights | About 5–7 m deep, 2.65 m high | Behind the pitches | M_STONE | Low charcoal strip to 17B |
| fronts | Glazed shops with fascias and awnings | One ground floor | Parking side | M_STONE, M_PANE, M_LAMP | Warm late-opening shopfronts on the door line |
