# Radzymińska, west-side tenements

## 1. Identity

The west side has two groups of pre-war houses around a visible green gap. The nearer run drops abruptly from five levels to a low arched shop volume. In the north trio the brick middle front rises beside pale neighbours.

The daylight survey used August 2026 Google façades and Mapillary at (1875, −2665).
[Street and building background](https://fotopolska.eu/Warszawa/u82237%2Cul_Radzyminska.html)

## 2. Massing

3D check: refs/radzyminska/3dtiles/radzyminska_top.png 2026-12-04

Survey box `1853,-2755,1907,-2669`. The replacement outline centres are (1860, -2678), (1866, -2689), (1872, -2699), (1881, -2722), (1888, -2733), (1897, -2746).
Ridges and setbacks follow the top and orbit views. Heights are measured above local grade.
Housing levels use about 3.2 m. School levels use about 3.7 m. Taller bases and attic roofs account for the remaining height where visible.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| South shop tenement (1860, -2678) | h 17.5 m (LoD2), 6 corners, 13 x 11 m, 142 m2. LoD2 roof bands 18 m (15 m²), 19 m (124 m²) | Five floors and a grey shallow roof. Shops form a separate plinth at the curb. | fixed: 16 m walls, 18.5 m ridge |
| Second shop tenement (1866, -2689) | h 17.5 m (LoD2), 7 corners, 13 x 11 m, 143 m2. LoD2 roof bands 18 m (9 m²), 19 m (126 m²) | Five levels, weathered plaster over brick and a low grey ridge offset from the adjacent one. | fixed: 16 m walls, 18.8 m ridge |
| South house of the north trio (1881, -2722) | h 17.5 m (LoD2), 9 corners, 16 x 13 m, 206 m2. LoD2 roof bands 17 m (128 m²), 18 m (70 m²) | Four main levels with taller ground, grey pitched roof and light side wall. | fixed: 14.5 m walls, 17 m ridge |
| Brick middle house of the north trio (1888, -2733) | h 17.5 m (LoD2), 9 corners, 17 x 13 m, 213 m2. LoD2 roof bands 20 m (176 m²), 21 m (32 m²) | Five levels over the shop row and a patched grey roof. | fixed: 16.2 m walls, 19.8 m ridge |
| North house of the trio (1897, -2746) | h 17.5 m (LoD2), 4 corners, 13 x 10 m, 133 m2. LoD2 roof bands 20 m (112 m²), 21 m (19 m²) | Five levels, shallow grey cap and red-brown ground level at the edge of the row. | fixed: 16.2 m walls, 19.9 m ridge |
| Low arched corner shop (1872, -2699) | h 7.6 m (LoD2), 18 corners, 13 x 11 m, 135 m2. LoD2 roof bands 10 m (126 m²) | Two tall floors and a shallow grey cap, with the end drawing back from its taller neighbour. | match: 7.4 m walls, 9.5 m ridge |
| Part at 1880, -2705 | h 7.6 m (LoD2), 4 corners, 9 x 6 m, 49 m2. LoD2 roof bands 0 m (45 m²) | Open tree-lined gap with no readable standing roof | not ours: vacant gap. The survey leaves its city data for review |
| Part at 1881, -2751 | h 4.3 m (OSM tag only), 4 corners, 5 x 4 m, 20 m2 | Very small yard structure behind the northwest trio | not ours: separate fixture |

## 3. Facade

- Near run, south to north `[1, 1, 1.2, 1, 1]`, `[1, 1, 1.2, 1, 1]` and low shop `[1, 1, 1.4]`. The wider top axes have narrow iron balconies. The square shop bases and arched opening stay on the street edge.
- North row `[1, 1, 1.2, 1, 1]`, `[1, 1, 1.3, 1, 1, 1]` and `[1, 1, 1.2, 1, 1]`. No two houses share a continuous cornice. The exposed green-gap walls remain plain.

Use dark frames on the shop bases, pale sashes and narrow rails above. Several brick and weathered plaster tones distinguish the northern trio. At the lower shop the old arched passage carries the warm transom.

Use `kit_rhythm` for each listed sequence. Use TEE or mullion bars from the lean casements, with simpler bars on the smaller bays. Rear courts get plain panes. Use head and trim only where the survey shows real surrounds, with `kit_shade` under the eaves and above the shop openings.

## 4. Roof

Reference `refs/radzyminska/3dtiles/radzyminska_top.png`. Massing includes the large separate roof planes and upper steps. Small roof features are confined to the main ranges. Leave the gaps between the yards and neighbours open.

- South shop tenement has hip roofing in `#646067`.
- Second shop tenement has hip roofing in `#585b64`.
- Low arched corner shop has hip roofing in `#65616a`.
- South house of the north trio has hip roofing in `#656671`.
- Brick middle house of the north trio has hip roofing in `#60616a`.
- North house of the trio has hip roofing in `#66676e`.

## 5. Colour and material

Wall colours come from the daylight survey.

- South shop tenement uses `#b19c88`.
- Second shop tenement uses `#9b8273`.
- Low arched corner shop uses `#a08c78`.
- South house of the north trio uses `#c4b7a5`.
- Brick middle house of the north trio uses `#a17b69`.
- North house of the trio uses `#a39a8c`.

Accent `#53483e`. Window frames `#eee8d9`. The wall, accent and frame have distinct values at driving distance. Walls and roofs use M_STONE. Windows use M_PANE, with M_PAVILION for the continuously lit entry glass.

## 6. Ground

Use shopfronts for the visible upholstery and small retail bays. An arched entry turns back into the low shop property. Use invented words in the shop fascias.
Keep the visible breaks and setbacks open at street level.

The upholstery shop in the north trio gets `TAPICER` (upholstery). The low arched property keeps its own entrance.

## 7. Night and hours

Night check: no night photo (address and street searches found daytime façades and tram photographs without these night façades), family default

Family: residential grid, screens and shop glass

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | one arched passage and residential stairs | warm amber | dusk to dawn | kit_crown_band (M_PAVILION transom) |
| stairwells | central stairs in the west-side tenements | warm cream | all night, sparser late panes | kit_stair_strip and kit_crown_band |

By day and in rain: Morning light hits the east-facing brick above the shops. Late low sun reaches the side walls at the gap and wet pavement catches small warm rectangles at night.

## 8. Detail level and budget

L2. Triangle budget 2950, rounded from the 2718-triangle facade plan before building. Review the roof and silhouette in the turntable and 3D comparison, top pair first, then review the facades across the four day-to-night close-up rows.

```sh
python3 -I tools/facade_budget.py tenement_window:79 balcony_run:11 shade:8 gateway:1 shopfront:8 chimney:7 panes:48 casement:25 --base=480 --budget=2950
```

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| volume-49 | hip | 18.5 m nominal top | South shop tenement | M_STONE | Five floors and a grey shallow roof. Shops form a separate plinth at the curb. |
| volume-41 | hip | 18.8 m nominal top | Second shop tenement | M_STONE | Five levels, weathered plaster over brick and a low grey ridge offset from the adjacent one. |
| volume-38 | hip | 9.5 m nominal top | Low arched corner shop | M_STONE | Two tall floors and a shallow grey cap, with the end drawing back from its taller neighbour. |
| volume-46 | hip | 17 m nominal top | South house of the north trio | M_STONE | Four main levels with taller ground, grey pitched roof and light side wall. |
| volume-40 | hip | 19.8 m nominal top | Brick middle house of the north trio | M_STONE | Five levels over the shop row and a patched grey roof. |
| volume-45 | hip | 19.9 m nominal top | North house of the trio | M_STONE | Five levels, shallow grey cap and red-brown ground level at the edge of the row. |
| street | dressed casements and shades | the counted rows and axes above | street edges | M_PANE and M_STONE | Plaster, brick and grouped bays |
| entry | shopfront or gateway | the identified ground-floor bays | street and courtyard approach | M_STONE and M_PAVILION | Low active base and warm entry |
