# Szkoła Podstawowa nr 73 at Białostocka 10/18

## 1. Identity

The school at the Brzeska corner has a long red hip with two broad crossing volumes, three grey classroom levels and a slightly raised centre. The connected pale sports hall is the current west wing, opened in April 2024. [School history](https://www.twoja-praga.pl/praga/ulice/2604.html), [sports hall opening](https://www.twoja-praga.pl/info/informacje/12036.html)

## 2. Massing

The captures show the original school, while the 2024 street photos, architect reference and current map show the completed hall. Keep the distance between the old school and the western tenements, the big great-room box behind the pale Białostocka annex and the short school link. The office and residential slabs east of Brzeska are separate.

3D check: refs/bialostocka_school/3dtiles/bialostocka_school_top.png 2026-12-04

Survey with `python3 -I tools/massing_parts.py 966,-2272,1100,-2178 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| part at 1093, -2245 | h 24.1 m (LoD2), 9 corners, 44 x 13 m, 549 m2 | Taller corner housing across Brzeska | not ours: opposite corner |
| Classroom bar and roof ends | 22 corners, 63 × 16 m, 982 m², 14.2 m tag with LoD2 bands 14–18 m | Three grey floors with red hips and alternating setbacks | fixed: 12.1 m eave and 17.2 m ridge |
| Central crossing hip | Centre of same plan; 18 m LoD2 band | A wider raised roof towards Brzeska with lower tips at both ends | fixed: 12.65 m centre walls, 18.0 m ridge |
| part at 1086, -2191 | h 14.2 m (LoD2), 15 corners, 16 x 27 m, 289 m2 | Separate slab to the southeast | not ours: housing east of the school grounds |
| Sports hall | 44 × 26 m, 1156 m², h 14 m, current OSM only | Ground west of the school in the older capture. New pale flat-roof hall in the 2024 reference | differs: show the completed gym box to 11.8 m per recent evidence |
| Street annex | 28 × 11 m, 303 m², h 14 m, current OSM only | Trees in the older capture. Three rows with pale upper box and charcoal ground at the corner in 2024 street photos | differs: current 12.6 m flat upper volume over 2.9 m dark base |
| part at 988, -2180 | h 7.6 m (LoD2), 8 corners, 28 x 13 m, 254 m2 | Small roof behind the neighbouring tenements | not ours: workshop court |
| part at 974, -2188 | h 4.3 m (LoD2), 11 corners, 26 x 5 m, 133 m2 | Low yard feature under trees | not ours: behind Białostocka houses |
| part at 1027, -2255 | h 4.0 m (OSM tag only), 4 corners, 5 x 2 m, 10 m2 | Small verge fixture | not ours: outside hall shell |
| part at 1039, -2191 | h 4.0 m (OSM tag only), 4 corners, 2 x 1 m, 3 m2 | Tiny freestanding part | not ours: schoolyard fixture |
| School link | Small 23 m² connector, h 3.5 m, current OSM only | Older orbit shows an open gap. Current outlines and school plans show a single-storey link | differs: retain current 3.5 m link |
| part at 1042, -2226 | h 3.5 m (OSM tag only), 5 corners, 6 x 5 m, 26 m2 | Small structure just inside the Brzeska edge | not ours: separate yard fixture |

## 3. Facade

Use three levels of classroom casements with white `Bars.CROSS` over the low stone base. The Brzeska axis is `[1, 1, 1, -0.55, 1, 1, 1.2, 1, 1.2, 1, 1, -0.55, 1, 1, 1]` with the sheltered central entrance. The short Białostocka return is `[1, 1.2, 1]`. The new pale street hall face has two grouped wide and three short openings, `[1.65, 1.65, 1, 0.8, 0.8]`, over narrow basement slots in the dark base. Use plain panes on the yard side.

## 4. Roof

The original roof is muted red with a continuous yard-side slope, hipped ends, a crossing hip towards Brzeska and pale stacks along the ridge. The two new boxes use a charcoal flat lid. The old roof and open east yard are visible in the top capture. The new street block is confirmed by the 2024 Mapillary photos and the hall is shown in the architect’s render. [Hall architect](https://bdr-architekci.pl/projekty/szkolna-hala-sportowa/)

## 5. Colour and material

Use wall grey-beige `#b1a89a` on the original school and pale aggregate `#c7c3b5` on the hall. Use a blue-grey `#62605d` accent and ivory `#e9e7df` frames. Muted red `#a45653` tile and grey flat lids. Use M_STONE and M_PANE.

## 6. Ground

The Brzeska entrance and the paved hall approach stay clear. Preserve the court east of the gym and the trees in the new front setback.

## 7. Night and hours

Night check: no night photo (school and sports-hall coverage shows daylight exteriors), family default

Family: floodlit stone

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | under the recessed Brzeska entrance and in the hall vestibule | warm cream | dusk and evening, shuts by dead of night | kit_lobby with closing schedule |

By day and in rain: Late sun warms the west tile and the neutral hall wall. Wet approach paving catches the sports foyer light.

## 8. Detail level and budget

L2 triangle budget 2100. The pre-build estimate is 1826 triangles, including all massing and the proposed facade pass. Phase 1 uses the top and orbit comparisons. Phase 2 uses the day, dusk, night and late-night closeups.

```sh
python3 -I tools/facade_budget.py casement_dressed:72 casement:54 panes:50 lesenes:1:13 gateway:1 shade:9 chimney:5 --base=422 --budget=2100
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| classrooms | long hipped volume and crossing hip | 63 m street edge, 18.0 m highest ridge | Brzeska | M_STONE plaster and tile | red roof and central projection |
| sports | two modern boxes and short link | 11.8–12.6 m high, 3.5 m link | Białostocka and south yard | M_STONE stucco | pale high hall with dark plinth |
| faces | kit_casements, kit_gateway and kit_lobby | three rows and two entries | Brzeska, Białostocka and yards | M_STONE, M_PANE and M_PAVILION | school and hall opening rhythms |
