# Allegro, Sonata at Grochowska 357

## 1. Identity

This is the Sonata block with a red tiled L, a stepped flat east arm and a garden court open south toward Jeziorko Kamionkowskie. Three large stair heads interrupt the northern roof slope. Bliska Residence at Bliska 17 is a separate property 329 m north and awaits its own 3D views. [Sonata from the lake](https://fotopolska.eu/893485,foto.html) · [Bliska Residence owner](https://bliskaresidence.pl/)

## 2. Massing

3D check: refs/allegro_bliska/3dtiles/allegro_bliska_top.png 2026-12-01

The supplied capture log dates the images to 2026-12-05. Survey `python3 -I tools/massing_parts.py 2060,-1430,2255,-1285 --heights`. The Allegro name ring centres on (2159.4, −1355.0) and gives the U's width, bearing and unequal arms. Its outline is in the landmark index, but there is no matching OSM shell or LoD2 run in the baked building payload.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Allegro north crossbar | North band in the named 53-corner U, about 60 × 15 m, no baked building run | Seven levels to the eaves, 7 × 3.2 m. The street front steps back at both shoulders. Red main tile, deeper shade on the street slope, shorter warm-salmon dormer caps in three groups | fixed: 22.4 m eaves, recessed shoulders and a red hipped ridge near 27.7 m |
| Allegro west garden arm | Long western leg of the U, about 14 × 50 m from the bar | Equal-height wing runs farther toward the lake. Its red ridge turns at 90 degrees into the north ridge. Raised dormers repeat along the west pitch | fixed: join the hip at the corner and retain the long south end |
| Allegro east garden arm | Short leg of the U, about 14 × 30 m below the crossbar | Six levels, 6 × 3.2 m. Light parapets against brown-grey membrane | fixed: 19.2 m lowest flat deck |
| East arm terrace setbacks | Part of the east arm's named ring | Two successively shorter upper volumes recede away from the lake | fixed: separate flat levels at 22.4 and 25.6 m |
| Northern stair heads | Three shallow breaks in the north outline, with no separate roof parts | Three pronounced stair heads with pink caps | fixed: retain three projecting enclosed stacks |
| Western stair heads | Two deeper breaks in the west outline | Two matching stair stacks face the adjacent block | fixed: retain two west projections below the red ridge |
| Smaller dormers | No separate parts in the map | Smaller dormers alternate between the tall heads, repeat on the long west pitch and face the court | fixed: add plain small roof volumes |
| Garden court | Void between legs | Planted, open on the lake side, with paths and a small circular fountain | match: preserve the opening and the unroofed court |
| Unnamed part at 2132, −1378 | h 4.3 m, 5 corners, 118 m². OSM shell only | Narrow grey access terrace or service enclosure just northwest of the tiled wing | not ours: separate access outline beside the complex |
| Unnamed part at 2084, −1368 | h 37.3 m, 53 corners, LoD2 from 20 to 35 m | Taller white flat-roof slab to the west | not ours: neighbouring housing |
| Part at 2136, −1426 | h 14.2 m, LoD2 17–19 m | Lower pitched frontage on the far side of the north access | not ours: northern street frontage |
| Part at 2159, −1412 | h 14.2 m, LoD2 around 18 m | Separate pitched frontage alongside the northern block | not ours: northern street frontage |
| Part at 2150, −1412 | h 7.6 m, LoD2 near 10 m | Lower attached range behind the frontage | not ours: northern courtyard building |
| Part at 2130, −1414 | h 4.3 m, LoD2 near 4 m | Small one-storey roof | not ours: northern courtyard outbuilding |
| Part at 2141, −1401 | h 4.3 m, 8 corners, 108 m² | Small low structure in the northern court | not ours: northern courtyard structure |
| East residential block and narrow link | Outside Allegro's named ring. The survey has no building centre here | A separate beige terrace block across a narrow slot, linked at podium level | not ours: neighbouring Sonata block beyond the owned east arm |
| Bliska Residence | Separate named ring at 2169, −1684, with no baked building parts in its box | Beyond the supplied Allegro aerial coverage | differs: parked pending its own top and orbit views |

## 3. Facade

The 186-degree face and north orbit show three tall stair fields. The north wall uses `[1, 1, -0.8, 1, 1, 1, -0.8, 1, 1, 1, -0.8, 1, 1]`, with the negatives reserving the stair fields for `kit_stair_strip`. Seven floor lines include a plain base and a narrower upper rank. The west return has two tall projecting stairs and uses `[1, 1, 1.15, 1.25, -1.13, 1.2, 1.27, -1.10, 1.20]` from north to south. At the lake ends use `[1.4, 1, 1.4]` on the tiled arm and `[1, 1.4, 1]` on the flat arm, with broad balcony runs. The 240-degree orbit only partly reveals the east return, which uses a provisional `[1, 1, -0.8, 1, 1]`. The north court wall has seven stacks of loggias. The court returns use flat panes behind balcony runs, broken at the terraces on the east. The public faces retain mullions.

## 4. Roof

In `refs/allegro_bliska/3dtiles/allegro_bliska_top.png`, the long red roofs form an L around two court sides. Keep the five taller crests over stair stacks, alternating small red dormers, and the distinctly lighter stepped flat terraces on the east arm. Warm tile stays visible on the sun-facing slopes.

## 5. Colour and material

Wall pale porcelain `#e0d9c9`, accent deeper beige `#a18d77` at the terrace and stair stacks, flat frames graphite `#545453`. Stair mullions are pale `#d5ccbc`. Tiled roof `#a65b4a`, terrace membrane `#928477`, light terrace edging `#d2c6b6`. Use M_STONE for solid masses and M_PANE or M_PAVILION for glazing.

## 6. Ground

Keep the court open toward the lakeside walk. Use recessed entrance glazing at the north and west stair axes. A short place-name card identifies Allegro and Sonata. The tower estate to the west has its own access.

## 7. Night and hours

Night check: no night photo (searches for the Allegro name and Grochowska 357 surfaced daytime views), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| stairwells | three north and two west stair axes, including the heads | warm cream | all night | kit_stair_strip with palace_warm and kit_crown_band |
| lobby | recessed north entry and smaller stair doors | amber-white | all night | kit_lobby |

By day and in rain: The lake ends and west hip are warmed by late sun. Wet access paving catches small groups of vertical stair lights while the court stays dim.

## 8. Detail level and budget

L2 triangle budget 3000, planned at 2834. Review the open court, the junction of the tiled ridges and the stepped east arm from above before evaluating the street axes.

```sh
python3 -I tools/facade_budget.py casement:82 casement_dressed:86 loggia:42 balcony_run:18 stair_strip:5:7 panes:58 shade:12 --base=310 --budget=3000
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| north_bar | long prism with hipped cap | 60 × 15 m, eaves 22.4 m | north court edge | M_STONE porcelain and red tile | long tiled crown |
| west_arm | return with joined hip | 14 × 50 m from the bar | west court edge | M_STONE porcelain and red tile | long lake-facing end |
| east_arm | three flat terraces | 14 × 30 m, 19.2–25.6 m | east court edge | M_STONE beige and grey membrane | south-facing height steps |
| roof_heads | raised hipped volumes | five large and smaller roof bays | north and west slopes | M_STONE salmon and tile | rhythm in the roof plan |
| flats | kit_rhythm, kit_casements, kit_loggia, kit_balcony_run and kit_shade | six to seven floors | street and lake ends | M_STONE and M_PANE | punched outer walls and deep court balconies |
| circulation | kit_stair_strip and kit_lobby | five stacks and one north lobby | access faces | M_PAVILION and M_PANE | warm vertical light |
