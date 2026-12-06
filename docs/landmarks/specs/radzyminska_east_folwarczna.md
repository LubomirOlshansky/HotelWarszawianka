# Radzymińska infill south of Folwarczna

## 1. Identity

Contemporary brick and glass infill stands on the east pavement opposite the green setback. The two mapped ranges connect around an open C-shaped yard, with a thin roof step and a light end wall.

The daylight survey used August 2026 Google façades and Mapillary at (1824, −2544).
[Street and building background](https://fotopolska.eu/Warszawa/u82237%2Cul_Radzyminska.html)

## 2. Massing

3D check: refs/radzyminska_start/3dtiles/radzyminska_start_top.png 2026-12-04

Survey box `1799,-2508,1859,-2440`. The replacement outline centres are (1808, -2473), (1831, -2470).
Ridges and setbacks follow the top and orbit views. Heights are measured above local grade.
Housing levels use about 3.2 m. School levels use about 3.7 m. Taller bases and attic roofs account for the remaining height where visible.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Southwest wing of the new Radzymińska building (1808, -2473) | h 20.8 m (OSM tag only), 6 corners, 22 x 17 m, 331 m2 | Six levels and the end of one continuous flat roof. Pale flank toward the gap and an open inner court. | fixed: 19.3 m deck |
| Main C-shaped infill south of Folwarczna (1831, -2470) | h 20.8 m (OSM tag only), 28 corners, 58 x 43 m, 1218 m2. LoD2 roof bands 6 m (22 m²), 7 m (63 m²) | Six storeys wrap an open court. Small rooftop enclosures rise above the flat grey deck. The darker retail base is street-wide. | fixed: keep the open C and low service ends at 19.5 m |
| C-block roof enclosures | Within outline 1831, -2470 | Two compact grey boxes on the flat court roof. | fixed: two small projections above the continuous deck |

## 3. Facade

- Radzymińska face, from the south `[1, 2, 1, 2, 1, 1, 2, 1, 2, 1, 1]`. The two bay classes are windows and horizontal recessed loggias, above five residential rows and the recessed retail base.
- South end `[-1.2, 1, 1, -1.2]` and Folwarczna return `[1, 2, 1, 1, 2, 1]`. Dark charcoal recess and muted cream siding. Use plainer panes inside the open court.

Use aluminium casements and deeply shaded horizontal loggias. The street base has dark piers, grocery glazing and a recessed entrance. The shorter end uses the blind end-wall fields. The rear faces use simple panes.

Use `kit_rhythm` for each listed sequence. Use TEE or mullion bars from the lean casements, with simpler bars on the smaller bays. Rear courts get plain panes. Use head and trim only where the survey shows real surrounds, with `kit_shade` under the eaves and above the shop openings.

## 4. Roof

Reference `refs/radzyminska_start/3dtiles/radzyminska_start_top.png`. Massing includes the large separate roof planes and upper steps. Small roof features are confined to the main ranges. Leave the gaps between the yards and neighbours open.

- Southwest wing of the new Radzymińska building has flat roofing in `#686672`.
- Main C-shaped infill south of Folwarczna has flat roofing in `#656977`.

## 5. Colour and material

Wall colours come from the daylight survey.

- Southwest wing of the new Radzymińska building uses `#a98774`.
- Main C-shaped infill south of Folwarczna uses `#a47d6e`.

Accent `#625d58`. Window frames `#333d45`. The wall, accent and frame have distinct values at driving distance. Walls and roofs use M_STONE. Windows use M_PANE, with M_PAVILION for the continuously lit entry glass.

## 6. Ground

Shop bays occupy the ground strip on Radzymińska. Keep the court entrance in the open south-west break and the footpath clear under the plainer flank.
Yard finder identifies the grounds near (1818, −2454) and (1853, −2495). Keep the main C-shaped courtyard open, with its access along the break at the south.

Keep the corner grocery bay between the residential doors. Its planned sign is `SPOŻYWCZY` (grocer).

## 7. Night and hours

Night check: no night photo (address and street searches found daytime façades and tram photographs without these night façades), family default

Family: residential grid, screens and shop glass

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | recessed main lobby and stairs | warm amber | dusk to dawn | kit_lobby |
| stairwells | central stairs in the modern courtyard flats | warm cream | all night, sparser late panes | kit_stair_strip and kit_crown_band |

By day and in rain: West sun catches warm brick and lights the pale end wall. Wet paving picks up the shop and inner entrance glazing.

## 8. Detail level and budget

L2. Triangle budget 2125, rounded from the 1948-triangle facade plan before building. Review the roof and silhouette in the turntable and 3D comparison, top pair first, then review the facades across the four day-to-night close-up rows.

```sh
python3 -I tools/facade_budget.py casement_dressed:52 balcony_run:33 shade:5 gateway:1 shopfront:7 panes:16 --base=540 --budget=2125
```

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| volume-24 | flat | 19.3 m nominal top | Southwest wing of the new Radzymińska building | M_STONE | Six levels and the end of one continuous flat roof. Pale flank toward the gap and an open inner court. |
| volume-28 | flat | 19.5 m nominal top | Main C-shaped infill south of Folwarczna | M_STONE | Six storeys wrap an open court. Small rooftop enclosures rise above the flat grey deck. The darker retail base is street-wide. |
| street | dressed casements and shades | the counted rows and axes above | street edges | M_PANE and M_STONE | Plaster, brick and grouped bays |
| entry | shopfront or gateway | the identified ground-floor bays | street and courtyard approach | M_STONE and M_PAVILION | Low active base and warm entry |
