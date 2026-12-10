# Kawęczyńska, north-east front

## 1. Identity

At the east map edge the pale four-storey front with small balconies resumes the north street wall after the landscaped gap. Its short rear wing and dark pitched roofs make a distinct corner plot.

The daylight survey used August 2026 Google façades and Mapillary at (2082, −2522).
[Street and building background](https://fotopolska.eu/Warszawa/u87078%2Cul_Kaweczynska.html)

## 2. Massing

3D check: refs/kaweczynska_east/3dtiles/kaweczynska_east_top.png 2026-12-04

Survey box `2152,-2629,2182,-2575`. The replacement outline centres are (2168, -2591), (2163, -2609).
Ridges and setbacks follow the top and orbit views. Heights are measured above local grade.
Housing levels use about 3.2 m. School levels use about 3.7 m. Taller bases and attic roofs account for the remaining height where visible.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Eastern cream four-storey front (2168, -2591) | h 14.2 m (LoD2), 12 corners, 22 x 17 m, 278 m2. LoD2 roof bands 15 m (18 m²), 16 m (252 m²) | Four light plaster levels, an L-shaped plan and a pitched grey roof. | fixed: 12.8 m walls, 15.8 m ridge |
| Narrow brick courtyard return (2163, -2609) | h 10.9 m (LoD2), 10 corners, 22 x 7 m, 143 m2. LoD2 roof bands 14 m (136 m²) | Three floors with a shallow grey ridge following the narrow back wing. | fixed: 10 m walls, 12.2 m ridge |
| Part at 2172, -2619 | h 4.5 m (LoD2), 9 corners, 20 x 7 m, 136 m2. LoD2 roof bands 6 m (11 m²), 7 m (117 m²) | Historic timber outbuilding behind the front block | not ours: roof and mapped wall cross x = 2182 |

## 3. Facade

- Front of the cream house `[1, 1.2, 1, 1.2, 1]` across three levels above the low shop and entry floor. Two narrow iron balcony stacks. The perpendicular visible face picks up `[1, 1, -1, 1]` on the cream return, with unadorned brick on the court wing.

Two slim stacks of dark rails flank the cream street front. Shop glazing bookends the entrance, and the short visible return has the stairs. The brick wing has plain yard glazing.

Use `kit_rhythm` for each listed sequence. Use TEE or mullion bars from the lean casements, with simpler bars on the smaller bays. Rear courts get plain panes. Use head and trim only where the survey shows real surrounds, with `kit_shade` under the eaves and above the shop openings.

## 4. Roof

Reference `refs/kaweczynska_east/3dtiles/kaweczynska_east_top.png`. Massing includes the large separate roof planes and upper steps. Small roof features are confined to the main ranges. Leave the gaps between the yards and neighbours open.

- Eastern cream four-storey front has hip roofing in `#656771`.
- Narrow brick courtyard return has hip roofing in `#66666a`.

## 5. Colour and material

Wall colours come from the daylight survey.

- Eastern cream four-storey front uses `#ded7c7`.
- Narrow brick courtyard return uses `#9a715f`.

Accent `#53483e`. Window frames `#eee8d9`. The wall, accent and frame have distinct values at driving distance. Walls and roofs use M_STONE. Windows use M_PANE, with M_PAVILION for the continuously lit entry glass.

## 6. Ground

The corner shop glass sits below the pale wall. Keep the green gap toward the tall slab to the west and the narrow passage to the rear range.
Keep the visible breaks and setbacks open at street level.

## 7. Night and hours

Night check: no night photo (address and street searches found daytime façades and tram photographs without these night façades), family default

Family: residential grid, screens and shop glass

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | street entrance and stairs | warm amber | dusk to dawn | kit_lobby |
| stairwells | central stairs in the cream corner block | warm cream | all night, sparser late panes | kit_stair_strip and kit_crown_band |

By day and in rain: South-west light brightens the pale corner wall. The dark grey roof and green gap separate the frontage after dark, with a faint reflection at the entry.

## 8. Detail level and budget

L2. Triangle budget 1075, rounded from the 982-triangle facade plan before building. Review the roof and silhouette in the turntable and 3D comparison, top pair first, then review the facades across the four day-to-night close-up rows.

```sh
python3 -I tools/facade_budget.py tenement_window:20 casement_dressed:12 balcony_run:6 shade:3 gateway:1 shopfront:2 chimney:4 panes:16 --base=200 --budget=1075
```

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| volume-68 | hip | 15.8 m nominal top | Eastern cream four-storey front | M_STONE | Four light plaster levels, an L-shaped plan and a pitched grey roof. |
| volume-72 | hip | 12.2 m nominal top | Narrow brick courtyard return | M_STONE | Three floors with a shallow grey ridge following the narrow back wing. |
| street | dressed casements and shades | the counted rows and axes above | street edges | M_PANE and M_STONE | Plaster, brick and grouped bays |
| entry | shopfront or gateway | the identified ground-floor bays | street and courtyard approach | M_STONE and M_PAVILION | Low active base and warm entry |
