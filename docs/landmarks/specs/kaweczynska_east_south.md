# Kawęczyńska, south front through the Burke plot

## 1. Identity

The south front steps down from a taller plastered house to exposed red-brown brick with a square courtyard passage. Loose rear ranges and the slim Burke plot preserve the breaks before the tram grounds.

The daylight survey used August 2026 Google façades and Mapillary at (2082, −2522).
[Street and building background](https://dzieje.pl/wiadomosci/podpisano-umowe-na-remont-drewniaka-burkego-na-warszawskiej-pradze)

## 2. Massing

3D check: refs/kaweczynska_east/3dtiles/kaweczynska_east_top.png 2026-12-04

Survey box `2052,-2535,2148,-2466`. The replacement outline centres are (2078, -2502), (2100, -2511), (2110, -2520), (2120, -2506), (2074, -2485), (2063, -2480), (2131, -2516), (2138, -2513).
Ridges and setbacks follow the top and orbit views. Heights are measured above local grade.
Housing levels use about 3.2 m. School levels use about 3.7 m. Taller bases and attic roofs account for the remaining height where visible.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Narrow north–south courtyard wing (2120, -2506) | h 17.5 m (LoD2), 21 corners, 21 x 7 m, 127 m2. LoD2 roof bands 19 m (121 m²) | A taller narrow range turns away from the street, with a distinct gray roof. | fixed: 15.4 m walls, 18 m ridge |
| Western plaster tenement (2078, -2502) | h 14.2 m (LoD2), 20 corners, 26 x 15 m, 335 m2. LoD2 roof bands 17 m (298 m²), 18 m (26 m²) | Four street levels with a shallow grey roof. The rear edge steps toward the yard. | fixed: 13 m walls, 16.8 m ridge |
| Burke plot masonry range (2138, -2513) | h 14.2 m (LoD2), 6 corners, 30 x 7 m, 196 m2. LoD2 roof bands 14 m (119 m²), 16 m (70 m²) | Four tall brick levels and grey roof on the perpendicular masonry range. | fixed: 12.8 m walls, 15.5 m ridge |
| Detached rear range on the west plot (2063, -2480) | h 10.9 m (LoD2), 8 corners, 19 x 13 m, 237 m2. LoD2 roof bands 14 m (175 m²), 15 m (58 m²) | A three-level dark-roof rear building stands behind the frontages. | fixed: 10.1 m walls, 13.7 m ridge |
| Brick tenement and gateway (2100, -2511) | h 10.9 m (LoD2), 23 corners, 23 x 19 m, 333 m2. LoD2 roof bands 14 m (287 m²), 15 m (30 m²) | Three full levels, a lower dark-grey ridge and a rear opening from the street. | fixed: 10 m walls, 13.8 m ridge |
| Burke timber outbuilding (2131, -2516) | h 7.6 m (LoD2), 6 corners, 25 x 6 m, 147 m2. LoD2 roof bands 1 m (146 m²) | Two low timber levels with a shallow dark roof, alongside the higher masonry wall. | fixed: 5.7 m walls, 6.9 m ridge |
| West yard return (2074, -2485) | h 7.6 m (LoD2), 9 corners, 23 x 6 m, 143 m2. LoD2 roof bands 9 m (32 m²), 10 m (103 m²) | A two-level narrow return runs back toward the detached range. | match: 7 m walls, 9 m ridge |
| Single-storey east connector (2110, -2520) | h 4.3 m (LoD2), 6 corners, 16 x 5 m, 80 m2. LoD2 roof bands 5 m (66 m²), 20 m (7 m²) | One low strip links the street wing to the perpendicular range behind it. | match: 3.9 m walls, 4.5 m ridge |
| Part at 2117, -2493 | h 4.3 m (OSM tag only), 4 corners, 6 x 3 m, 17 m2 | Small roof beyond the thin courtyard wing | not ours: standalone shed |

## 3. Facade

- Western street house `[1, 1, 1.25, 1, 1, 1]` and adjoining red-brick front `[1, 1.6, 1, 1, 1, 1, 1]`. Use four and three principal storeys with pale sashes. The wider lower axis in the brick front is a real square gateway, independent of the windows above it.
- Short masonry end facing the street `[1, -1, 1]`. The Burke timber wing has a narrow `[1, 1]` end and two rows on its courtyard face, pale-green frames on dark timber. Keep the height changes between the rear blocks.

The taller west house has plaster, dark rails and shop glass. The lower brick house has a squared passage and a warm overlight. The Burke timber return uses muted green frames (#a7b29d) and the adjacent masonry gable has a blind centre.

Use `kit_rhythm` for each listed sequence. Use TEE or mullion bars from the lean casements, with simpler bars on the smaller bays. Rear courts get plain panes. Use head and trim only where the survey shows real surrounds, with `kit_shade` under the eaves and above the shop openings.

## 4. Roof

Reference `refs/kaweczynska_east/3dtiles/kaweczynska_east_top.png`. Massing includes the large separate roof planes and upper steps. Small roof features are confined to the main ranges. Leave the gaps between the yards and neighbours open.

- Western plaster tenement has hip roofing in `#5f6069`.
- Brick tenement and gateway has hip roofing in `#5b5d66`.
- Single-storey east connector has hip roofing in `#68666a`.
- Narrow north–south courtyard wing has hip roofing in `#60616a`.
- West yard return has hip roofing in `#5c5e65`.
- Detached rear range on the west plot has hip roofing in `#66666b`.
- Burke timber outbuilding has hip roofing in `#58575b`.
- Burke plot masonry range has hip roofing in `#646267`.

## 5. Colour and material

Wall colours come from the daylight survey.

- Western plaster tenement uses `#a59f92`.
- Brick tenement and gateway uses `#946a55`.
- Single-storey east connector uses `#8d7468`.
- Narrow north–south courtyard wing uses `#997663`.
- West yard return uses `#a0988c`.
- Detached rear range on the west plot uses `#a18c79`.
- Burke timber outbuilding uses `#6c4a3d`.
- Burke plot masonry range uses `#9b6b57`.

Accent `#715043`. Window frames `#e1d9ca`. The wall, accent and frame have distinct values at driving distance. Walls and roofs use M_STONE. Windows use M_PANE, with M_PAVILION for the continuously lit entry glass.

## 6. Ground

The brick passage leads into the courtyard. Use the surviving shop openings at the plastered west end. Retain the gap along the timber wing and keep the street-level boards in the heritage colour family when the restored face is confirmed. The November 2026 report describes ongoing restoration and documented historic joinery. [November 2026 update](https://wawa.info/artykul/przy-kaweczynskiej-n2584490)
Keep the visible breaks and setbacks open at street level.

## 7. Night and hours

Night check: no night photo (address and street searches found daytime façades and tram photographs without these night façades), family default

Family: residential grid, screens and shop glass

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | brick passage and stairs | warm amber | dusk to dawn | kit_crown_band (M_PAVILION transom) |
| stairwells | central stairs in the street-side flats | warm cream | all night, sparser late panes | kit_stair_strip and kit_crown_band |

By day and in rain: The low sun warms the west gables and orange brick catches it above the tram tracks. The wet north-facing pavement picks up dim floor and doorway light.

## 8. Detail level and budget

L2. Triangle budget 2275, rounded from the 2096-triangle facade plan before building. Review the roof and silhouette in the turntable and 3D comparison, top pair first, then review the facades across the four day-to-night close-up rows.

```sh
python3 -I tools/facade_budget.py tenement_window:44 casement_dressed:24 balcony_run:6 shade:6 gateway:1 shopfront:4 chimney:8 panes:64 --base=520 --budget=2275
```

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| volume-81 | hip | 16.8 m nominal top | Western plaster tenement | M_STONE | Four street levels with a shallow grey roof. The rear edge steps toward the yard. |
| volume-77 | hip | 13.8 m nominal top | Brick tenement and gateway | M_STONE | Three full levels, a lower dark-grey ridge and a rear opening from the street. |
| volume-92 | hip | 4.5 m nominal top | Single-storey east connector | M_STONE | One low strip links the street wing to the perpendicular range behind it. |
| volume-75 | hip | 18 m nominal top | Narrow north–south courtyard wing | M_STONE | A taller narrow range turns away from the street, with a distinct gray roof. |
| volume-80 | hip | 9 m nominal top | West yard return | M_STONE | A two-level narrow return runs back toward the detached range. |
| volume-79 | hip | 13.7 m nominal top | Detached rear range on the west plot | M_STONE | A three-level dark-roof rear building stands behind the frontages. |
| volume-93 | hip | 6.9 m nominal top | Burke timber outbuilding | M_STONE | Two low timber levels with a shallow dark roof, alongside the higher masonry wall. |
| volume-78 | hip | 15.5 m nominal top | Burke plot masonry range | M_STONE | Four tall brick levels and grey roof on the perpendicular masonry range. |
| street | dressed casements and shades | the counted rows and axes above | street edges | M_PANE and M_STONE | Plaster, brick and grouped bays |
| entry | shopfront or gateway | the identified ground-floor bays | street and courtyard approach | M_STONE and M_PAVILION | Low active base and warm entry |
