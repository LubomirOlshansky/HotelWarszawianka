# Prosta Office Center

## 1. Identity

`prosta_office` covers the named office building at ul. Prosta 51, between Prosta,
Wronia and Pańska near Rondo Daszyńskiego. The outline and views identify this
building. The Prosta 36 address in the brief belongs to Generation Park X.
[Ghelamco project](https://ghelamco.com/projects/poland/prosta-office-center/),
[Generation Park facade contractor](https://masfacades.com/pl/portfolio/generation-park/)

## 2. Massing

Use the named `centrum.json` outline centred near (−2506, 392). Use the Wronia
corner (−2540.4, 388.2) as the local origin, with u along Prosta toward the east
(0.9463, −0.3233) and v into the site (0.3233, 0.9463). Set heights from Prosta
pavement grade. The three street-facing bays share one slab. The shorter
Pańska projections front an enclosed atrium below the central skylight.

3D check: refs/prosta_office/3dtiles/prosta_office_top.png 2026-11-29

Map measurements use `python3 -I tools/massing_parts.py -2580,335,-2433,455 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Prosta Office Center at −2506, 392 and main office slab | h 37.3 m, LoD2; 56 corners, 91 × 31 m, 2,637 m². Two high bands at about 42 m, 1,049 and 899 m² | Ten-storey silhouette including the tall glazed base, three canopy bays on Prosta and glazing wrapping the Wronia corner | fixed with a main slab to about 39 m, plus the light metal crown and roof plant |
| Three Pańska projections | LoD2 terrace band about 24 m, 296 m² around −2494, 401 | Three lower stone frames with glazed gaps and walk-out roofs in front of the taller office floors | match the 24 m step, with the three terraces and their recessed links |
| East end and low links | LoD2 lower band about 10 m, 317 m² around −2460, 379 | Two-storey office extension meets the buildings to the east. Low roof pieces also appear between the Pańska projections | match at 9.8 m. The neighbouring tenement roofs begin beyond this link |
| Atrium and crown | High bands register the office roof, with no separately named atrium | The flat crown has two equipment decks, a curved central skylight and a vent bank at each rounded end. No open courtyard | fixed with the glazed roof and roof equipment inside the named outline |
| Office House plot at −2487, 451 | h 34.0 m, 53 corners, 67 × 69 m, 3,804 m²; scattered old LoD2 patches at 8 and 11 m | Plot beyond Pańska, with clearance and older low fabric in the capture | not ours, the Office House plot across Pańska |
| Part at −2551, 421 | h 24.8 m, 4 corners, 4 × 2 m, 1 m², OSM only | West of Wronia on the works parcel; no independent office volume discernible | not ours, west-side works parcel fragment |
| Part at −2561, 392 | h 24.8 m, 5 corners, 4 × 2 m, 1 m², OSM only | West of Wronia on the works parcel; no independent office volume discernible | not ours, west-side works parcel fragment |
| East part at −2441, 370 | h 20.8 m, 45 corners, 26 × 20 m, 350 m²; LoD2 20 and 25 m | Separate older building and back wing between Prosta and Pańska | not ours, the tenement beside the east link |
| Northeast part at −2445, 360 | h 20.8 m, 13 corners, 21 × 13 m, 263 m²; LoD2 8 and 22–27 m | Older Prosta street-wall block beside the office | not ours, the neighbouring Prosta frontage |
| Southeast part at −2439, 407 | h 14.2 m, 11 corners, 25 × 17 m, 365 m²; LoD2 18–19 m | Separate pale pitched-roof house across Pańska | not ours, the Pańska house opposite |
| Part at −2569, 411 | h 9.0 m, 17 corners, 38 × 35 m, 437 m², OSM only | Works parcel at the west end, in the Warsaw Unit area | not ours, west of Wronia |
| Part at −2433, 364 | h 4.3 m, 8 corners, 5 × 3 m, 11 m², LoD2 | Small element in the east buildings' yard | not ours, the east neighbours' yard |
| Parts at −2563, 391 and −2571, 394 | Each h 2.5 m, 4 corners, 1 × 1 m, 1 m², OSM only | Small elements on the west works parcel | not ours, west of Wronia |
| Part at −2571, 423 | h 2.5 m, 11 corners, 38 × 25 m, 962 m², OSM only | The low shed and temporary structures west of the office | not ours, separated by Wronia |
| Part at −2576, 400 | h 2.5 m, 11 corners, 38 × 7 m, 244 m², OSM only | The low shed and temporary structures west of the office | not ours, separated by Wronia |
| Part at −2579, 397 | h 2.5 m, 4 corners, 1 × 1 m, 2 m², OSM only | Small element in the works parcel | not ours, separated by Wronia |

## 3. Facade

Eight office ribbons above the tall base on Prosta, with visibly pale slab bands,
dark aluminium mullions and two narrow glazed seams. Represent the three broad
groups in west-to-east order with 20, 17 and 18 slim mullion modules. The base
uses the group rhythm `[3, -0.75, 3]` within each outer wing and a
clear double-height centre behind the canopy and columns. The Wronia end
returns the ribbons on either side of one tall glazed seam, with 5, 2 and 5
modules. The least visible east return uses a coarser glass grid above the
tenements and shared procedural glazing below.

The upper four bands show above Pańska's 24 m terraces. Use 12, 11 and 12
paired modules across the upper groups. Each of the three
lower groups has five stone-framed window fields separated by wide piers
(`kit_rhythm` weights `[1, 1, 1, 1, 1]`). Each field has two narrow lights
and dark spandrels. Ground glazing follows the groups, with a recessed
hospitality entrance and paired columns at the centre. The lower east link
continues the small stone and glass bays. The broad terrace roofs face the
slab, with low metal edges.

## 4. Roof

In `refs/prosta_office/3dtiles/prosta_office_top.png` the metal crown is pale
silver grey, with three canopy segments on each long face and a break across
both short ends. Within it sit two light grey rectangular equipment decks,
vent banks at the curved ends, and a shallow blue-grey barrel skylight over
the gap between decks. Group the small roof units around both deck centres,
with the denser group on the east deck.

## 5. Colour and material

Use cool alloy grey wall bands (`#bbc5c7`), warm limestone at the base and
Pańska frames (`#cec8b9`), and dark blue-grey aluminium (`#374955`). Glass is
muted blue-green (`#7fa4b1`). Use pale silver for the canopy roof (`#c6c9c8`)
and light grey roof decks (`#adb4b6`). Use shared stone and pane material codes.

## 6. Ground and night

Keep the entrance canopy and flanking columns on Prosta, the glazed canopy and
recessed entrance on Pańska, and glazed shop fronts near Wronia. Use the shared
lit pavilion code in both lobbies and light groups of adjacent office panes
after hours. Follow the solid ground-wall stretches with shallow collision
boxes, keeping the entrance recesses and canopies open.

## 7. Detail level and budget

L2 triangle budget 3000. The pre-build estimate was 2876 triangles, rounded up
to the L2 ceiling. One site mesh in the shared material.

```sh
python3 -I tools/facade_budget.py ribbon:12:20 ribbon:12:17 ribbon:12:18 curtain:5:45 curtain:15:9 shopfront:12 canopy:2 lesenes:1:42 --base=420 --budget=3000
```

Check the massing with the paired turntable before building the elevations.
Use a finished day and night closeup sheet for the driving view.

## 8. Parts table

| ID | Shape | Size | Position | Material | Feature |
| --- | --- | --- | --- | --- | --- |
| shell | Stepped flat prisms | 81 × 25 × 39 m; three southern volumes to 24 m and low link to 9.8 m | Named outline | M_STONE, alloy grey and limestone | Tall slab above three lower Pańska projections and east link |
| roof | Segmented metal overhang, plant decks and barrel | Two roof decks and central skylight within the 81 m crown | Top of shell | M_STONE, pale grey and blue-grey | Split crown, light roof fields and vent banks |
| office glazing | `kit_ribbon`, `kit_curtain` | Eight north bands, four exposed south, glazed seams | Prosta, Pańska upper slab and ends | M_PANE, blue-green and dark aluminium | Horizontal glass bands with narrow joints |
| Pańska fields | `kit_rhythm`, `kit_curtain` | Three sets of five broad fields | South projections | M_PANE, blue-green and limestone | Stone-framed vertical glazing and terrace edge |
| entrances | `kit_curtain`, `kit_canopy`, `kit_shopfront` | Tall lobbies and ground bands | Prosta, Pańska and Wronia | M_PAVILION, M_PANE and M_STONE | Recessed entrances, stone fins and shop glass |
