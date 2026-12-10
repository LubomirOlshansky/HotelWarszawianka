# Music school at Kawęczyńska 23/25

## 1. Identity

The pale music school stands behind trees on the opposite side of the tram street. It reads as a long four-level institutional block with a rear classroom projection and one narrow raised roof strip.

The daylight survey used August 2026 Google façades and Mapillary at (2082, −2522).
[Street and building background](https://www.twoja-praga.pl/praga/ulice/2009.html)

## 2. Massing

3D check: refs/kaweczynska_east/3dtiles/kaweczynska_east_top.png 2026-12-04

Survey box `2008,-2560,2060,-2519`. The replacement outline centres are (2037, -2537).
Ridges and setbacks follow the top and orbit views. Heights are measured above local grade.
Housing levels use about 3.2 m. School levels use about 3.7 m. Taller bases and attic roofs account for the remaining height where visible.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Music school at no. 23/25 (2037, -2537) | h 10.9 m (LoD2), 12 corners, 42 x 17 m, 662 m2. LoD2 roof bands 17 m (570 m²), 19 m (83 m²) | Four tall levels behind the fenced forecourt. Long flat grey roof, with a pronounced rectangular rear projection and a narrow raised strip. | fixed: 15 m T-shaped deck and raised roof strip, muted red per review |
| Part at 2018, -2550 | h 4.3 m (OSM tag only), 4 corners, 6 x 4 m, 24 m2 | Tiny roof on the farther block edge | not ours: separate annex |
| Rear classroom projection | The mapped rear outline has a shallow step | A flat-roofed projection about 19 m wide and 5 m deep extends from the north wall | fixed: widened the rear step into the visible classroom range |
| Raised school roof strip | Within outline 2037, -2537 | A narrow grey strip about 23 × 3 m rises above the main roof. | fixed: raised deck from 15.0 to 17.0 m, muted red per review |

## 3. Facade

- The street frontage behind the fence reads in three groups `[1, 1, 1, -0.5, 1, 1, 1, 1, 1, -0.5, 1, 1, 1]`, with four tall rows. The ends have `[1, 1]` and `[1, 1, 1]` respectively. Check the tree-screened end bays in the facade review. Use pale metal frames with TEE bars.

Pale walls, four classroom rows and a restrained darker window surround sit below the red deck. The middle entrance is set off by the paired breaks in the bay rhythm. Keep the rear glazing plain.

Use `kit_rhythm` for each listed sequence. Use TEE or mullion bars from the lean casements, with simpler bars on the smaller bays. Rear courts get plain panes. Use head and trim only where the survey shows real surrounds, with `kit_shade` under the eaves and above the shop openings.

## 4. Roof

Reference `refs/kaweczynska_east/3dtiles/kaweczynska_east_top.png`. Massing includes the large separate roof planes and upper steps. Small roof features are confined to the main ranges. Leave the gaps between the yards and neighbours open.

- Music school at no. 23/25 has a flat deck in muted red `#98594d` and a raised strip in `#89574e`, as requested in review. The 3D Tiles top shows the deck as grey.

## 5. Colour and material

Wall colours come from the daylight survey.

- Music school at no. 23/25 uses `#dbd5c6`.

Accent `#8c8477`. Window frames `#eeeae0`. The wall, accent and frame have distinct values at driving distance. Walls and roofs use M_STONE. Windows use M_PANE, with M_PAVILION for the continuously lit entry glass.

## 6. Ground

The gate in the fence leads across a short courtyard to the slightly projecting middle bay. Keep the planted forecourt clear.
Keep the visible breaks and setbacks open at street level.

## 7. Night and hours

Night check: no night photo (address and street searches found daytime façades and tram photographs without these night façades), family default

Family: screens and shop glass

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | central entrance glass | warm cream | arrival and closing hours, dark late | kit_lobby (closing schedule) |

The classrooms stay dark after closing. The entrance is the only scheduled night glazing.

By day and in rain: The south wall catches low sun on the light stone and the recessed panes mirror sky. Reflections at night stay within the fenced entrance path.

## 8. Detail level and budget

L2. Triangle budget 950, rounded from the 865-triangle facade plan before building. Review the roof and silhouette in the turntable and 3D comparison, top pair first, then review the facades across the four day-to-night close-up rows.

```sh
python3 -I tools/facade_budget.py casement_dressed:55 shade:2 panes:8 --base=185 --budget=950
```

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| volume-4 | flat | 15 m nominal top | Music school at no. 23/25 | M_STONE | Four tall levels behind the fenced forecourt. Long flat grey roof, with a pronounced rectangular rear projection and a narrow raised strip. |
| street | dressed casements and shades | the counted rows and axes above | street edges | M_PANE and M_STONE | Plaster, brick and grouped bays |
| entry | shopfront or gateway | the identified ground-floor bays | street and courtyard approach | M_STONE and M_PAVILION | Low active base and warm entry |
