# Former school at Kawęczyńska 12

## 1. Identity

The former Roesnerowa school is a perpendicular brick range behind the trees opposite Folwarczna, with a narrow street end, a lower entrance attachment, and a flat grey roof.

The daylight survey used August 2026 Google façades and Mapillary at (1930, −2482).
[Street and building background](https://bedeker.waw.pl/index.php/2020/02/18/dawne-gimnazjum-roesnerowej-ul-kaweczynska-12-w-warszawie/)

## 2. Massing

3D check: refs/kaweczynska/3dtiles/kaweczynska_top.png 2026-12-04

Survey box `1918,-2450,1953,-2406`. The replacement outline centres are (1938, -2431), (1927, -2437).
Ridges and setbacks follow the top and orbit views. Heights are measured above local grade.
Housing levels use about 3.2 m. School levels use about 3.7 m. Taller bases and attic roofs account for the remaining height where visible.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Former school at no. 12 (1938, -2431) | h 14.2 m (LoD2), 7 corners, 33 x 10 m, 285 m2. LoD2 roof bands 18 m (21 m²), 19 m (250 m²) | Four tall levels of pale buff and red brick. Long grey flat deck runs perpendicular to the street, with a pale perimeter. | fixed: 17.8 m flat deck |
| Low west entrance attachment (1927, -2437) | h 4.5 m (LoD2), 6 corners, 8 x 8 m, 52 m2. LoD2 roof bands 5 m (49 m²) | Single low dark roof on the entrance side, below the street end. | match: 4.7 m flat deck |
| Part at 1926, -2419 | h 4.3 m (LoD2), 4 corners, 9 x 4 m, 38 m2. LoD2 roof bands 4 m (32 m²) | Low remains by the old school | not ours: adjacent ruins and grounds stay with the city |
| Part at 1934, -2415 | h 4.3 m (LoD2), 5 corners, 17 x 8 m, 136 m2. LoD2 roof bands 5 m (129 m²) | Low grey remains at the old school yard boundary | not ours: adjacent ruins and grounds stay with the city |

## 3. Facade

- The approximate street-end grouping between the trees is `[1, 1, 1, 1]`. The visible west side splits into `[1, 1, 1, -0.75, 1, 1, 1, 1]`. Use compact pale casements in four rows with brick lintels. Verify the counts behind the dense canopy at the facade review.

The road-facing end and long visible west wall have pale framed openings in the brick. Low entrance glazing sits in the small west attachment. Tree cover still makes the two short groups on the west side approximate.

Use `kit_rhythm` for each listed sequence. Use TEE or mullion bars from the lean casements, with simpler bars on the smaller bays. Rear courts get plain panes. Use head and trim only where the survey shows real surrounds, with `kit_shade` under the eaves and above the shop openings.

## 4. Roof

Reference `refs/kaweczynska/3dtiles/kaweczynska_top.png`. Massing includes the large separate roof planes and upper steps. Small roof features are confined to the main ranges. Leave the gaps between the yards and neighbours open.

- Former school at no. 12 has flat roofing in `#676771`.
- Low west entrance attachment has flat roofing in `#6e6868`.

## 5. Colour and material

Wall colours come from the daylight survey.

- Former school at no. 12 uses `#a37f6b`.
- Low west entrance attachment uses `#a08475`.

Accent `#8c8477`. Window frames `#eeeae0`. The wall, accent and frame have distinct values at driving distance. Walls and roofs use M_STONE. Windows use M_PANE, with M_PAVILION for the continuously lit entry glass.

## 6. Ground

The entrance is recessed to the west below the low roof. Keep the pavement and the green space at the base clear.
Keep the visible breaks and setbacks open at street level.

## 7. Night and hours

Night check: no night photo (address and street searches found daytime façades and tram photographs without these night façades), family default

Family: screens and shop glass

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | school entrance glazing | warm cream | arrival and closing hours, dark late | kit_lobby (closing schedule) |

The classrooms stay dark after closing. The entrance is the only scheduled night glazing.

By day and in rain: Late sun lights the long west brick side and leaves the street gable shaded. The wet entrance path catches a small warm reflection.

## 8. Detail level and budget

L2. Triangle budget 825, rounded from the 752-triangle facade plan before building. Review the roof and silhouette in the turntable and 3D comparison, top pair first, then review the facades across the four day-to-night close-up rows.

```sh
python3 -I tools/facade_budget.py casement_dressed:40 shade:2 chimney:3 panes:16 --base=200 --budget=825
```

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| volume-26 | flat | 17.8 m nominal top | Former school at no. 12 | M_STONE | Four tall levels of pale buff and red brick. Long grey flat deck runs perpendicular to the street, with a pale perimeter. |
| volume-100 | flat | 4.7 m nominal top | Low west entrance attachment | M_STONE | Single low dark roof on the entrance side, below the street end. |
| street | dressed casements and shades | the counted rows and axes above | street edges | M_PANE and M_STONE | Plaster, brick and grouped bays |
| entry | shopfront or gateway | the identified ground-floor bays | street and courtyard approach | M_STONE and M_PAVILION | Low active base and warm entry |
