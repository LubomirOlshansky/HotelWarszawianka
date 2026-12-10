# Radzymińska 2–4, corner of Kawęczyńska

## 1. Identity

The pointed corner of Radzymińska 2 divides the two streets. Its flat-looking grey roof slopes shallowly toward the fork, and the projecting beige ends and darker low shop row step back toward the courtyard.

The daylight survey used August 2026 Google façades near the fork and Mapillary at (1780, −2403).
[Street and building background](https://www.tubylotustalo.pl/spoleczne-archiwum/365-kaweczynska)

## 2. Massing

3D check: refs/radzyminska_start/3dtiles/radzyminska_start_top.png 2026-12-04

Survey box `1746,-2436,1810,-2379`. The replacement outline centres are (1768, -2395), (1783, -2402), (1774, -2418), (1786, -2426), (1795, -2413).
Ridges and setbacks follow the top and orbit views. Heights are measured above local grade.
Housing levels use about 3.2 m. School levels use about 3.7 m. Taller bases and attic roofs account for the remaining height where visible.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| No. 2 corner tenement (1768, -2395) | h 17.5 m (LoD2), 32 corners, 32 x 27 m, 464 m2. LoD2 roof bands 21 m (129 m²), 22 m (321 m²) | Five courses including the ground shops and a tall base on the point of the fork. Broad dull-grey roof pinches down toward the splayed point. | fixed: 18.4 m walls, 21.9 m ridge |
| No. 4 low street shops (1774, -2418) | h 4.3 m (LoD2), 11 corners, 22 x 13 m, 260 m2. LoD2 roof bands 4 m (251 m²) | One low retail range continues the Radzymińska frontage north of the corner. | fixed: 3.8 m deck |
| Small east service link (1783, -2402) | h 4.3 m (OSM tag only), 8 corners, 9 x 5 m, 32 m2 | Low service roof on the Kawęczyńska side, behind the taller street wall. | match: 3.7 m walls, 4.2 m ridge |
| Yard return behind the shops (1786, -2426) | h 4.3 m (LoD2), 8 corners, 38 x 7 m, 191 m2. LoD2 roof bands 4 m (189 m²) | Low narrow grey roof turns at right angles away from the street. | fixed: 3.8 m deck |
| Low yard shop footprint (1795, -2413) | h 4.3 m (LoD2), 4 corners, 19 x 6 m, 106 m2. LoD2 roof bands 0 m (101 m²) | Short low yard range with a pale grey cap partly screened by foliage. | fixed: 3.4 m deck |
| Part at 1795, -2435 | h 4.3 m (OSM tag only), 6 corners, 10 x 4 m, 38 m2 | Small independent roof farther into the gap | not ours: separate fixture outside the corner parcel |

## 3. Facade

- Radzymińska front from the fork `[1, 1, 1.25, 1, 1, 1.25, 1, 1]`. Kawęczyńska front `[1, 1.25, 1, 1, 1.25, 1, 1]`. Count four housing rows plus the light shop base, with dark iron balconies on the wider axes.
- No. 4 retail front `[1.35, 1.35, 1, 1.35]` under the low grey deck. The north-side entrance return has `[1, -1, 1]`. The plain yard block has no street-dressed upper floor.

The two prominent façades have separate shop rows and iron rails under the wider bays. The north-side entry gets the warm overlight and landing windows. The low separate retail block has its own four shop openings.

Use `kit_rhythm` for each listed sequence. Use TEE or mullion bars from the lean casements, with simpler bars on the smaller bays. Rear courts get plain panes. Use head and trim only where the survey shows real surrounds, with `kit_shade` under the eaves and above the shop openings.

## 4. Roof

Reference `refs/radzyminska_start/3dtiles/radzyminska_start_top.png`. Massing includes the large separate roof planes and upper steps. Small roof features are confined to the main ranges. Leave the gaps between the yards and neighbours open.

- No. 2 corner tenement has hip roofing in `#555a64`.
- Small east service link has hip roofing in `#626166`.
- No. 4 low street shops has flat roofing in `#555865`.
- Yard return behind the shops has flat roofing in `#656972`.
- Low yard shop footprint has flat roofing in `#62656a`.

## 5. Colour and material

Wall colours come from the daylight survey.

- No. 2 corner tenement uses `#c4bdae`.
- Small east service link uses `#aaa297`.
- No. 4 low street shops uses `#8d8276`.
- Yard return behind the shops uses `#9d9384`.
- Low yard shop footprint uses `#a49b8c`.

Accent `#53483e`. Window frames `#eee8d9`. The wall, accent and frame have distinct values at driving distance. Walls and roofs use M_STONE. Windows use M_PANE, with M_PAVILION for the continuously lit entry glass.

## 6. Ground

Keep the pointed foot clear of the zebra and tram setts. Shop bays and the court route sit behind the north end, with the small cross-wing turning into the yard.
Yard finder identifies the yard near (1786, −2409) and a narrow gap near (1783, −2424). Reserve its open path and keep the observed yard return below the corner house.

## 7. Night and hours

Night check: no night photo (address and street searches found daytime façades and tram photographs without these night façades), family default

Family: residential grid, screens and shop glass

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | north-side courtyard entry | warm amber | dusk to dawn | kit_crown_band (M_PAVILION transom) |
| stairwells | central stairs in the corner house | warm cream | all night, sparser late panes | kit_stair_strip and kit_crown_band |

By day and in rain: Low sun reaches the pointed Radzymińska wall and the base near the fork. Amber gate and pale shop glazing reflect on the setts.

## 8. Detail level and budget

L2. Triangle budget 2425, rounded from the 2226-triangle facade plan before building. Review the roof and silhouette in the turntable and 3D comparison, top pair first, then review the facades across the four day-to-night close-up rows.

```sh
python3 -I tools/facade_budget.py tenement_window:58 casement_dressed:20 balcony_run:10 shade:6 gateway:1 shopfront:9 chimney:6 panes:40 --base=360 --budget=2425
```

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| volume-10 | hip | 21.9 m nominal top | No. 2 corner tenement | M_STONE | Five courses including the ground shops and a tall base on the point of the fork. Broad dull-grey roof pinches down toward the splayed point. |
| volume-111 | hip | 4.2 m nominal top | Small east service link | M_STONE | Low service roof on the Kawęczyńska side, behind the taller street wall. |
| volume-90 | flat | 3.8 m nominal top | No. 4 low street shops | M_STONE | One low retail range continues the Radzymińska frontage north of the corner. |
| volume-91 | flat | 3.8 m nominal top | Yard return behind the shops | M_STONE | Low narrow grey roof turns at right angles away from the street. |
| volume-73 | flat | 3.4 m nominal top | Low yard shop footprint | M_STONE | Short low yard range with a pale grey cap partly screened by foliage. |
| street | dressed casements and shades | the counted rows and axes above | street edges | M_PANE and M_STONE | Plaster, brick and grouped bays |
| entry | shopfront or gateway | the identified ground-floor bays | street and courtyard approach | M_STONE and M_PAVILION | Low active base and warm entry |
