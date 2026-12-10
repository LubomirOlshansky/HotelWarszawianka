# Radzymińska infill at Wołomińska

## 1. Identity

Two modern ranges turn from Radzymińska towards Wołomińska, with a charcoal ground strip under warm veneer and flat graphite decks. The L opens towards the north yard.

The daylight survey used August 2026 Google façades and Mapillary at (1875, −2665).
[Construction dates and building description](https://www.twoja-praga.pl/praga/ulice/10515.html)

## 2. Massing

3D check: refs/radzyminska/3dtiles/radzyminska_top.png 2026-12-04

Survey box `1858,-2642,1929,-2578`. The replacement outline centres are (1889, -2608), (1877, -2630).
The live 3D Tiles view predates the occupied infill. The street-level roofline and height are visible in the August 2026 view. The courtyard plan follows the current OSM outlines. Heights are measured above local grade.
Housing levels use about 3.2 m. School levels use about 3.7 m. Taller bases and attic roofs account for the remaining height where visible.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Joined Radzymińska infill range (1877, -2630) | h 20.8 m (OSM tag only), 29 corners, 22 x 15 m, 303 m2. LoD2 roof bands 0 m (1 m²) | Six levels and a long flat deck, with deep rectangular breaks at the party edge. | fixed: 19 m deck |
| Radzymińska and Wołomińska infill (1889, -2608) | h 20.8 m (OSM tag only), 36 corners, 56 x 40 m, 1104 m2 | Open lot and trees. The August 2026 street view shows the occupied six-level infill. | differs: newer construction, provisional 19.2 m flat range from the mapped L and current street count |
| Part at 1911, -2636 | h 4.3 m (LoD2), 4 corners, 22 x 5 m, 98 m2. LoD2 roof bands 1 m (90 m²) | Low intervening garages at the rear access | not ours: separate yard row |

## 3. Facade

- Radzymińska sides `[1, 2, 1, 2, 1, 2, 1, 1]` and `[2, 1, 2, 1, 1, 2]` over five housing rows and a shop level. Alternating square casements and recessed wide loggias with dark rails. The shorter Wołomińska front has `[1, 1, 2, 1, 1, 2, 1]`.

Provisional facade and roof. Follow the August 2026 street photographs for the warm panels and charcoal balcony bands. The older live 3D Tiles views predate the new buildings. The recent street photographs establish the visible heights and street openings.

Use `kit_rhythm` for each listed sequence. Use TEE or mullion bars from the lean casements, with simpler bars on the smaller bays. Rear courts get plain panes. Use head and trim only where the survey shows real surrounds, with `kit_shade` under the eaves and above the shop openings.

## 4. Roof

The live top view shows the earlier site. The visible modern roofline is flat and the massing uses two graphite decks. A current overhead photograph is needed to verify parapets, roof plant and smaller steps to close the roof review.

- Radzymińska and Wołomińska infill has flat roofing in `#5d6370`.
- Joined Radzymińska infill range has flat roofing in `#5b626e`.

## 5. Colour and material

Wall colours come from the daylight survey.

- Radzymińska and Wołomińska infill uses `#ad896f`.
- Joined Radzymińska infill range uses `#a99c8a`.

Accent `#625d58`. Window frames `#333d45`. The wall, accent and frame have distinct values at driving distance. Walls and roofs use M_STONE. Windows use M_PANE, with M_PAVILION for the continuously lit entry glass.

## 6. Ground

Use clear shop windows in the concrete base and one warm glazed entry. The inner yard stays open beside Wołomińska.
Keep the visible breaks and setbacks open at street level.

## 7. Night and hours

Night check: no night photo (address and street searches found daytime façades and tram photographs without these night façades), family default

Family: residential grid, screens and shop glass

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | ground entry and stairwells | warm amber | dusk to dawn | kit_lobby |
| stairwells | central stairs in the Wołomińska corner flats | warm cream | all night, sparser late panes | kit_stair_strip and kit_crown_band |

By day and in rain: The Radzymińska wall catches the evening sun. Warm patches under the dark retail band reflect on wet pavement.

## 8. Detail level and budget

L2. Triangle budget 1950, rounded from the 1804-triangle facade plan before building. Review the roof and silhouette in the turntable and 3D comparison, top pair first, then review the facades across the four day-to-night close-up rows.

```sh
python3 -I tools/facade_budget.py casement_dressed:55 balcony_run:31 shade:5 gateway:1 shopfront:5 panes:16 --base=420 --budget=1950
```

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| volume-135 | flat | 19.2 m nominal top | Radzymińska and Wołomińska infill | M_STONE | Six floors and a flat L-shaped envelope. The corner reaches its full height at Radzymińska. |
| volume-136 | flat | 19 m nominal top | Joined Radzymińska infill range | M_STONE | Six levels and a long flat deck, with deep rectangular breaks at the party edge. |
| street | dressed casements and shades | the counted rows and axes above | street edges | M_PANE and M_STONE | Plaster, brick and grouped bays |
| entry | shopfront or gateway | the identified ground-floor bays | street and courtyard approach | M_STONE and M_PAVILION | Low active base and warm entry |
