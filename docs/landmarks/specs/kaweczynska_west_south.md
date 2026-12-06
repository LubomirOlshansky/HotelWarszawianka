# Kawęczyńska 4 and the south-side infill

## 1. Identity

The broad Datyner tenement sits on the south side of the fork. Its five-level plaster front fronts a real yard, with dark balconies and timber doors under a grey roof. The brick infill at its east end keeps its own slot and roof steps.

The daylight survey used August 2026 Google façades near the fork and Mapillary at (1780, −2403).
[Street and building background](https://lapidarium.fundacja-hereditas.pl/index.php/2021/08/27/kamienica-wolfa-datynera-ul-kaweczynska-4/)

## 2. Massing

3D check: refs/kaweczynska/3dtiles/kaweczynska_top.png 2026-12-04

Survey box `1776,-2407,1867,-2346`. The replacement outline centres are (1799, -2364), (1813, -2355), (1821, -2366), (1839, -2374).
Ridges and setbacks follow the top and orbit views. Heights are measured above local grade.
Housing levels use about 3.2 m. School levels use about 3.7 m. Taller bases and attic roofs account for the remaining height where visible.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Brick slot block east of no. 4 (1821, -2366) | h 20.8 m (LoD2), 8 corners, 35 x 11 m, 305 m2. LoD2 roof bands 20 m (72 m²), 23 m (205 m²) | Six-storey brick-height frontage has a deep slot along its upper wall and a flat roof. | fixed: 19.2 m deck |
| Datyner front and courtyard wings (1799, -2364) | h 17.5 m (LoD2), 60 corners, 32 x 24 m, 546 m2. LoD2 roof bands 23 m (288 m²), 24 m (245 m²) | Five storeys with a tall shop base. Slate main range and two returns frame an open yard. | fixed: three ranges around the open court |
| Courtyard infill by the east side street (1839, -2374) | h 17.5 m (LoD2), 11 corners, 38 x 35 m, 1121 m2. LoD2 roof bands 16 m (224 m²), 22 m (770 m²) | Four to six levels, flat grey roof. A lower west arm and taller cream and brick return wrap an open centre. | fixed: two roof levels, lower to 15.2 m |
| Part at 1783, -2402 | h 4.3 m (OSM tag only), 8 corners, 9 x 5 m, 32 m2 | Small corner service link across the street | not ours: Radzymińska corner |
| Part at 1793, -2348 | h 4.3 m (OSM tag only), 10 corners, 6 x 5 m, 28 m2. LoD2 roof bands 0 m (2 m²), 7 m (2 m²) | Tiny court-side shed by the west wing | not ours: separate court fixture |
| Datyner rear link (1813, -2355) | h 4.3 m (LoD2), 6 corners, 14 x 11 m, 103 m2. LoD2 roof bands 7 m (98 m²) | One low rear link against the eastern return. | fixed: 4.2 m deck |
| Datyner west court wing | Within outline 1799, -2364 | West return comes off the principal pitched frontage and stops at the adjoining building. | fixed: separate hipped return with an open court edge |
| Datyner east court wing | Within outline 1799, -2364 | Narrow opposite return follows the right-hand wall into the court. | fixed: narrower hipped east range |
| Upper east infill and roof room | Within outline 1839, -2374 | The taller flat deck rises one to two levels above the low court return. | fixed: 19.2 m main body and upper terrace roof at 21.5 m |

## 3. Facade

- Datyner front, west to east `[1, 1, 1.25, 1, 1, 1.25, 1, 1, 1]` over four housing levels and a tall shop level. Balcony stacks at the two wider axes. The square timber gateway is between two groups of ground openings.
- Brick infill `[-2, 1, -2]` around the tall recessed slot. A wide shallow arched entrance takes the middle of the ground level. Along the east side street, the courtyard infill reads in `[1, 2, 1, 1, 2, 1, 1]` with wider glazed stacks.

Datyner has iron screens on the two wide upper stacks and a warm overlight to the square courtyard gate. The pastry shop sits in the east shop group. The brick slot block keeps its shallow arched entry and blind cheeks. The east return uses dark-framed wide loggias.

Use `kit_rhythm` for each listed sequence. Use TEE or mullion bars from the lean casements, with simpler bars on the smaller bays. Rear courts get plain panes. Use head and trim only where the survey shows real surrounds, with `kit_shade` under the eaves and above the shop openings.

## 4. Roof

Reference `refs/kaweczynska/3dtiles/kaweczynska_top.png`. Massing includes the large separate roof planes and upper steps. Small roof features are confined to the main ranges. Leave the gaps between the yards and neighbours open.

- Datyner front and courtyard wings has multiple range roofing in `#58595d`.
- Datyner rear link has flat roofing in `#626062`.
- Brick slot block east of no. 4 has flat roofing in `#59595c`.
- Courtyard infill by the east side street has multiple range roofing in `#656570`.

## 5. Colour and material

Wall colours come from the daylight survey.

- Datyner front and courtyard wings uses `#aa9d8a`.
- Datyner rear link uses `#a69583`.
- Brick slot block east of no. 4 uses `#ae7963`.
- Courtyard infill by the east side street uses `#a87e6c`.

Accent `#53483e`. Window frames `#eee8d9`. The wall, accent and frame have distinct values at driving distance. Walls and roofs use M_STONE. Windows use M_PANE, with M_PAVILION for the continuously lit entry glass.

## 6. Ground

The front yard gate takes the timber leaf and pale plaster against grey cobbles. The east building has a broad arched side opening at the pavement. Keep the rear court open for the three Datyner ranges.
The Datyner gate is visible from the tram street and documented by the social archive. Keep the open yard between the two returns.

Reserve a confectionery shopfront next to the gateway. Its planned sign is `CUKIERNIA` (pastry shop). The shuttered bay remains a separate opening.

## 7. Night and hours

Night check: no night photo (address and street searches found daytime façades and tram photographs without these night façades), family default

Family: residential grid, screens and shop glass

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | tagged timber gate overlight | warm amber | dusk to dawn | kit_crown_band (M_PAVILION transom) |
| stairwells | central stairs in Datyner estate at Kawęczyńska 4 | warm cream | all night, sparser late panes | kit_stair_strip and kit_crown_band |

By day and in rain: The late sun catches the west party edge and the taller east return. Wet cobbles pick up the timber gate's small amber overlight.

## 8. Detail level and budget

L2. Triangle budget 2000, rounded from the 1840-triangle facade plan before building. Review the roof and silhouette in the turntable and 3D comparison, top pair first, then review the facades across the four day-to-night close-up rows.

```sh
python3 -I tools/facade_budget.py tenement_window:38 casement_dressed:26 balcony_run:8 shade:6 gateway:2 shopfront:4 chimney:4 panes:32 --base=420 --budget=2000
```

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| volume-18 | split ranges | 20.2 m nominal top | Datyner front and courtyard wings | M_STONE | Five storeys with a tall shop base. Slate main range and two returns frame an open yard. |
| volume-17 | flat | 4.2 m nominal top | Datyner rear link | M_STONE | One low rear link against the eastern return. |
| volume-19 | flat | 19.2 m nominal top | Brick slot block east of no. 4 | M_STONE | Six-storey brick-height frontage has a deep slot along its upper wall and a flat roof. |
| volume-1 | split ranges | 15.2 m nominal top | Courtyard infill by the east side street | M_STONE | Four to six levels, flat grey roof. A lower west arm and taller cream and brick return wrap an open centre. |
| street | dressed casements and shades | the counted rows and axes above | street edges | M_PANE and M_STONE | Plaster, brick and grouped bays |
| entry | shopfront or gateway | the identified ground-floor bays | street and courtyard approach | M_STONE and M_PAVILION | Low active base and warm entry |
