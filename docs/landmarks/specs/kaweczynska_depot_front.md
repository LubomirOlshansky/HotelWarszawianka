# Kawęczyńska 16–18, depot frontage

## 1. Identity

The depot's former administration and housing building marks the curve with pale plaster, a tall red L-shaped roof and a lower brick neighbour. The brick guardhouse and the separate hall gable identify the depot approach behind the houses.

The daylight survey used August 2026 Google façades and Mapillary at (2082, −2522).
[Street and building background](https://www.twoja-praga.pl/praga/ulice/2009.html) and [Lapidarium depot photographs](https://lapidarium.fundacja-hereditas.pl/index.php/2021/08/31/kamienica-ul-kaweczynska-16/).

## 2. Massing

3D check: refs/kaweczynska_east/3dtiles/kaweczynska_east_top.png 2026-12-04

Survey box `1978,-2497,2049,-2377`. The replacement outline centres are (2005, -2466), (2034, -2481), (1999, -2435). The parking hall's front bay follows the depot track alignment.
Ridges and setbacks follow the top and orbit views. Heights are measured above local grade.
Housing levels use about 3.2 m. School levels use about 3.7 m. Taller bases and attic roofs account for the remaining height where visible.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| No. 16 tram depot administration and housing (2005, -2466) | h 17.5 m (LoD2), 30 corners, 45 x 31 m, 812 m2. LoD2 roof bands 18 m (58 m²), 20 m (511 m²), 22 m (225 m²) | Four full pale storeys and a tiled attic. Deep L plan turns into the yard with a red mansard and lower yard eave. | fixed: L-shaped mansard at 20.5 m |
| No. 18 (2034, -2481) | h 10.9 m (LoD2), 13 corners, 20 x 15 m, 261 m2. LoD2 roof bands 14 m (221 m²), 15 m (32 m²) | Three full brick levels with a grey pitched roof. Lower than the two street faces of no. 16. | match: 10.6 m walls, 13.8 m ridge |
| Part at 2035, -2464 | h 4.3 m (OSM tag only), 10 corners, 12 x 6 m, 67 m2 | Low service roof in the depot compound | not ours: tram operations, separate from street housing |
| No. 16 west return | Within outline 2005, -2466 | The red roof turns through ninety degrees with a distinct return ridge above the pale yard-facing walls. | fixed: separate south-running mansard from the street ridge |

| Brick depot gatehouse (1999, -2435) | h 4.3 m (LoD2), 5 corners, 9 x 5 m, 45 m². Flat roof band at about 4 m | Low, compact brick guardhouse near the yard tracks beside the mansard return | match: 4.3 m deck |
| Depot parking hall, west gable | Mapped yard tracks establish the fan and hall axis. Building outline absent from the map | Plain brick end wall with large track doors below the long grey pitched hall roof | fixed: one 12 m deep gable bay aligned to the fan, eave 7.7 m and ridge 10.9 m |

## 3. Facade

- No. 16 north street frontage `[1, 1, 1, 1, 1.35, 1, 1, 1, 1, 1, 1]` and west end `[1, 1, 1, 1, 1]`. Four main levels under the dark attic dormers. The west return has `[1, 1, -0.65, 1]`. Lines of shade and darker rustication read on the low portion.
- No. 18 north `[1, 1, 1, 1, 1, 1]` over a bright brick ground floor. The depot side uses plain panes. Keep real stone surrounds only at the heavier entries.

Cream plaster and a darker base articulate the administration building. Zinc-dark dormers break the red roof along the street. No. 18 and the small depot gatehouse are brick. The industrial gable has plain track doors under upper glazing. The yard track approaches remain clear.

Use `kit_rhythm` for each listed sequence. Use TEE or mullion bars from the lean casements, with simpler bars on the smaller bays. Rear courts get plain panes. Use head and trim only where the survey shows real surrounds, with `kit_shade` under the eaves and above the shop openings.

The gatehouse has `[1, 2, 1]` with a wide gate. The hall's simple track-door rhythm is `[1, 1, -0.65, 1, 1, 1, 1, 1]`.

## 4. Roof

Reference `refs/kaweczynska_east/3dtiles/kaweczynska_east_top.png`. Massing includes the large separate roof planes and upper steps. Small roof features are confined to the main ranges. Leave the gaps between the yards and neighbours open.

- No. 16 tram depot administration and housing has mansard roofing in `#a05849`.
- No. 18 has hip roofing in `#64646c`.
- The gatehouse has a low warm-grey deck in `#77544b`. The hall gable has a grey pitched roof in `#65666d`.

## 5. Colour and material

Wall colours come from the daylight survey.

- No. 16 tram depot administration and housing uses `#d4bd8a`.
- No. 18 uses `#8d6552`.

Accent `#a16f48`. Window frames `#f2ecdf`. The wall, accent and frame have distinct values at driving distance. Walls and roofs use M_STONE. Windows use M_PANE, with M_PAVILION for the continuously lit entry glass.

## 6. Ground

The building side faces the tram curve. Keep the rails and yard open. Low iron fence at the foot of the cream wall where the street view shows it.
Keep the visible breaks and setbacks open at street level.

## 7. Night and hours

Night check: no night photo (address and street searches found daytime façades and tram photographs without these night façades), family default

Family: residential grid, screens and shop glass

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | main residential doorway | warm amber | dusk to dawn | kit_lobby |
| stairwells | central stairs in depot administration and flats | warm cream | all night, sparser late panes | kit_stair_strip and kit_crown_band |
| edges | brick gatehouse above the wide door | amber | dusk to dawn | kit_edge_line (M_LAMP) |

By day and in rain: The west return gets direct low sun and the terracotta slopes face north and east over the tracks. Wet rails pick up muted amber from the main doorway.

## 8. Detail level and budget

L2. Triangle budget 2150, rounded from the 1978-triangle facade plan before building. Review the roof and silhouette in the turntable and 3D comparison, top pair first, then review the facades across the four day-to-night close-up rows.

```sh
python3 -I tools/facade_budget.py tenement_window:56 casement_dressed:24 shade:5 gateway:1 shopfront:1 chimney:8 panes:16 --base=410 --budget=2150
```

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| volume-74 | mansard | 20.5 m nominal top | No. 16 tram depot administration and housing | M_STONE | Four full pale storeys and a tiled attic. Deep L plan turns into the yard with a red mansard and lower yard eave. |
| volume-76 | hip | 13.8 m nominal top | No. 18 | M_STONE | Three full brick levels with a grey pitched roof. Lower than the two street faces of no. 16. |
| street | dressed casements and shades | the counted rows and axes above | street edges | M_PANE and M_STONE | Plaster, brick and grouped bays |
| entry | shopfront or gateway | the identified ground-floor bays | street and courtyard approach | M_STONE and M_PAVILION | Low active base and warm entry |
| gatehouse | brick guardhouse | 4.3 m roof | at the yard entrance | M_STONE and M_LAMP | warm overgate strip |
| hall gable | pitched brick bay | 52.9 m span, 10.9 m ridge | west end of the parking hall | M_STONE and M_PANE | plain industrial track-door openings |
