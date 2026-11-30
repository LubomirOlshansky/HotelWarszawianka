# Wojewódzka Stacja Sanitarno-Epidemiologiczna

## 1. Identity

The station at Żelazna 79 reads as a five-storey concrete slab with
continuous bands of pale window frames, a raised roof spine and a
painted end toward Chłodna. The station confirms a ground floor and
four upper storeys. [WSSE accessibility statement](https://www.gov.pl/web/wsse-warszawa/deklaracja-dostepnosci2)

## 2. Massing

Use the named `centrum.json` outline, with its elbow at
(−2440.4, −412.8). The main run points south-southeast along
(0.435, 0.900). Keep its shallow step at the south end. East and west
wings meet the north end, and a short glazed link leads to the west wing.

3D check: refs/sanepid/3dtiles/sanepid_top.png 2026-11-30

Map measurements use `python3 -I tools/massing_parts.py -2510,-450,-2380,-320 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Main slab and service spine | Named 13-corner outline, 58 × 64 m envelope, 1308 m², tagged 17.5 m. Main LoD2 bands at 21 and 23 m | Five levels of straight ribbons along a 58 m slab. Central grey mechanical spine above its flat roof | fixed with a 19.9 m slab and raised 22.9 m spine |
| Street wing | East arm of same outline, LoD2 band 265 m² at 17 m | Four lower rows under a shallow flat roof, reaching east toward Żelazna | match at 16.9 m along the east arm |
| West wing and link | West arm, LoD2 band about 11 m over 162 m² | Low grey deck and narrow seam of glazing alongside the taller slab | fixed with a 10.7 m solid wing and 8.8 m link |
| Northeast −2382, −425 | h 20.8 m, LoD2 at 23–24 m | Separate housing to the east, across Żelazna | not ours, east housing |
| Southwest −2474, −344 | h 17.5 m, LoD2 about 23 m | Residential corner building toward Chłodna | not ours, the nearby tenement |
| North −2437, −428 | h 14.2 m, LoD2 about 19 m | Separate pale building against the north side | not ours, beyond the rear boundary |
| Kamienica Markowskiego | h 7.6 m, LoD2 11–13 m | Low street house across Chłodna | not ours, across Chłodna |
| −2454, −378, −2462, −370 and −2474, −364 | Separate 4.3 m tags, LoD2 about 1–4 m | Three low service roofs south of the west arm | not ours, outside the named outline |
| −2493, −327 and −2501, −340 | Two 4.3 m tags, mixed LoD2 coverage | Small structures west of the station's frontage | not ours, beyond the grounds |

## 3. Facade

Five floor-height concrete bands wrap the slab. Use 35 modules facing
Żelazna and 29 across the exposed yard stretch, arranged in three
groups with narrow opaque joints. Each run has a pale mullion and shaded
head, and the glass varied by floor. The east wing uses 17 modules in
its four long rows and a three-module return. Use a narrower eight-bay
rhythm on the west wing and glazed bands across the connector.

The Chłodna end has two broad staggered blind wall panels with a narrow
vertical window strip between them. Use a flat, faded turquoise field
and muted blue and green blocks, following the captured mural era.
The July 2026 street panorama shows the panels repainted plain grey.
Retain the mural-era colour on this model to match the brief and the
3D orbit views. Early Mapillary photos show the earlier deeper blue.

## 4. Roof

The top capture shows grey flat membrane, a slim longitudinal penthouse
over the main slab and a parallel bank of small metal vents. The two
crosswings have simpler flat roofs. Parapet edges read as pale concrete.

## 5. Colour and material

Use pale warm concrete `#bfb9ab`, a darker grey base `#77796e`,
pale aluminium `#e3e6df` and blue-grey glass `#657785`. Roof decks are
slate grey `#54565a`. Use M_STONE, M_PANE and M_PAVILION.

## 6. Ground

Use shallow solid boxes around the shell walls and wings. Put a glazed
main entrance on the east side toward Żelazna, with a short canopy and
an unlit wall plaque. Keep the pavement and the outside of the fence clear.

## 7. Night and hours

Night check: no night photo (searches found only daylight views of the station), family default

Family: office tower

Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | main recessed entrance facing Żelazna | warm neutral | dusk to dawn | kit_lobby |
| stairwells | narrow slit between the two Chłodna gable panels | muted cool white | evening, fewer panes late | kit_stair_strip with office_rows |

By day and in rain: The Chłodna wall and yard face warm under low sun. Wet paving catches the vestibule's warm glow while upper office strips thin out late.

## 8. Detail level and budget

L2 triangle budget 1550. Pre-build estimate 1510, with a shared
allowance for shells, rooftop plant, base glass and paint fields.

```sh
python3 -I tools/facade_budget.py ribbon:10:35 ribbon:8:17 stair_strip:2:5 canopy:2 lesenes:2:13 --base=362 --budget=1550
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| slab | stepped concrete prism | 58 × 15 × 19.9 m | main axis | M_STONE concrete | Five office ribbon levels |
| east wing | flat prism | 9 × 30 × 16.9 m | Żelazna end of north crosswing | M_STONE and M_PANE | Four rows and entrance |
| west wing and link | two flat prisms | 10.7 m and 8.8 m high | yard end of crosswing | M_STONE and M_PANE | Low roof and glazed connector |
| gable | flush colour panels | two broad panels and a five-pane stair slit | end toward Chłodna | M_STONE paint and M_PANE | Turquoise mural field |
| roof | raised spine and vents | 56 m spine | main roof | M_STONE grey membrane | Pale rim and metal vent bank |
