# MDM: Plac Konstytucji and Marszałkowska to Plac Zbawiciela

Site `mdm` in `landmarks/srodmiescie.gd`. Surveyed on 3 December 2026 using both local 3D Tiles sets, 36 Street View frames and 21 Mapillary photos. The [national heritage register](https://nid.pl/wp-content/uploads/2026/02/MAZ-War-rej_12.02.2026.pdf#page=31) identifies the historic MDM I blocks and nearby tenements by address.

## 1. Identity

1. Three sandstone candelabras stand across the south end, on the pavement islands. The [Warsaw State Archives](https://warszawa.ap.gov.pl/wp-content/uploads/2021/07/Kronika136.pdf#page=60) describe a fluted stone shaft, eight lanterns and a central spire. Street View and the 3D top view show three stepped plinths in that line.
2. A heavy stone shop base, tall glazed openings, a mezzanine and a continuous horizontal course. The two long south gate wings have deep square-headed colonnades facing each other along narrow Marszałkowska. Plac Konstytucji 5 has a shallower portico on the square.
3. Above the base, closely spaced cream-stone window rows and occasional shallow iron balconettes. Pale end pavilions and projecting cornices give the ends more weight.
4. Flat grey roofs frame the square, with a dark red roof across the NE long block. Most height changes are shallow setbacks. The south hotel carries the red MDM neon.

## 2. Massing

3D check: refs/mdm/3dtiles/mdm_top.png 2026-12-18

The December 3 survey read both north-up tops (south approach in `refs/mdm_south/3dtiles/mdm_south_top.png`) and all eight orbits in each set. The December 18 pass A audit re-checked the Plac Konstytucji ring, corner pavilion and car parks against `refs/mdm/3dtiles/mdm_top.png`, all eight orbits (`mdm_h000..h315.png`), and Street View (`refs/mdm/streetview/`). Plan comes from OSM and the independent GUGiK runs. The old selector used 95 m around the square and 60 m along the axis to Plac Zbawiciela. The table also covers the wider survey box and connected MDM returns missed by that selector. Approximate heights use ~3.2 m per flat floor and taller 5–7 m shop and colonnade levels. Roof decks are above local grade.

```sh
python3 -I tools/massing_parts.py -680,1130,-380,1600 --min-h=10 --heights
```

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Waryńskiego slab (-601, 1480) | h 34.0 m (LoD2), 9 corners, 68 x 15 m, 1018 m2 | Tall detached grey slab west of Waryńskiego | not ours: across Waryńskiego, behind the ring |
| NE long block, upper ring (-484, 1238) | h 30.7 m (OSM tag only), 55 corners, 110 x 21 m, 1433 m2 | Eight levels including the tall base, a dark red flat sheet roof with higher ends | fixed: one 30.4 m range with 32.4 m ends |
| NE north gate (-528, 1171) | h 30.7 m (LoD2), 25 corners, 32 x 19 m, 489 m2 | Tall pavilion with open tall base, six upper rows and light coping over a flat grey and green cap | fixed: 29.9 m body and inset 32.3 m roof |
| NW long block (-602, 1288) | h 30.7 m (LoD2), 67 corners, 111 x 22 m, 1462 m2 | Tall base and six rows, short projecting ends and dark grey membrane over a recessed back | fixed: 29.5 m range, 31.4 m pavilion caps, 1.8 m portico recess and low back wing |
| Wspólna library-side neighbour (-393, 1253) | h 27.4 m (LoD2), 5 corners, 42 x 14 m, 564 m2 | Separate two-tone grey flat-roof building in the east interior | not ours: separate from MDM street front |
| Piękna north office (-403, 1146) | h 27.4 m (LoD2), 30 corners, 23 x 49 m, 696 m2 | Stepped office volumes under grey roofs | not ours: offices east of the gateway |
| SE gate (-443, 1363) | h 27.4 m (LoD2), 38 corners, 48 x 16 m, 728 m2 | Short square-facing head block with tall upper attic band and flat grey roof | fixed: 26.7 m eave and 28.6 m stepped deck |
| NE long block, ground ring (-482, 1238) | h 27.4 m (OSM tag only), 47 corners, 110 x 19 m, 1307 m2 | Same red-roof building as the upper ring | fixed: merged into the NE range |
| NE long block, front strip (-485, 1243) | h 27.4 m (OSM tag only), 77 corners, 110 x 3 m, 126 m2 | Continuous square-side pilaster line of the same range | fixed: absorbed into the NE range |
| SW gate / Hotel MDM (-529, 1400) | h 27.4 m (LoD2), 59 corners, 52 x 50 m, 1014 m2 | Seven principal levels, stepped grey roof and a narrow patinated coping patch on the Marszałkowska side | fixed: 27.9 m body, 30.3 m coping and inset crown |
| NW north gate (-616, 1198) | h 27.4 m (LoD2), 21 corners, 32 x 19 m, 588 m2 | Near-square seven-level pier of the gateway, light cap and grey roof with a green edge | fixed: 30.2 m body and 32.5 m inset cap |
| East Marszałkowska wing (-432, 1449) | h 24.1 m (LoD2), 17 corners, 96 x 20 m, 1296 m2 | Seven principal levels including tall open base, raised end bays above a long grey roof | fixed: 27.2 m body, 28.6 m ends, recessed colonnade |
| East south flank (-433, 1319) | h 24.1 m (LoD2), 66 corners, 22 x 79 m, 853 m2 | Narrow grey/silver flat-roof return past the red terminal block, with a bend and wings off Koszykowa | fixed: 28.2 m body and 29.4 m setback terminal |
| West Marszałkowska wing (-484, 1438) | h 24.1 m (OSM tag only), 74 corners, 96 x 20 m, 1286 m2 | Seven principal levels including deep open base, grey roof, higher terminal bays | fixed: 27.7 m body, 29.3 m ends, recessed colonnade |
| Domańskich block west-yard ranges (-494, 1527) | h 24.1 m (LoD2), 34 corners, 24 x 51 m, 776 m2 | Earlier court ranges with variable grey roof levels beside the historic house | not ours: preserve the older ranges |
| Upper Piękna courtyard block (-540, 1135) | h 24.1 m (LoD2), 33 corners, 22 x 24 m, 421 m2 | Separate grey residential court north of the gateway | not ours: separate courtyard group past the gateway |
| Waryńskiego side of hotel court (-540, 1466) | h 24.1 m (LoD2), 10 corners, 90 x 14 m, 1189 m2 | Seven- to eight-level detached-looking long range behind the hotel, grey flat lid and narrow ends | fixed: 28.4 m body and 29.7 m end setbacks |
| Waryńskiego low return (-546, 1530) | h 24.1 m (LoD2), 17 corners, 32 x 11 m, 303 m2 | Narrow grey end leg, six levels below taller Waryńskiego wing | fixed: lower 22.6 m linking volume |
| West south flank (-593, 1368) | h 24.1 m (LoD2), 49 corners, 62 x 37 m, 740 m2 | Long bent/slanted return, blue-grey flat roof and a projecting end | fixed: 25.7 m body and 28.0 m terminal |
| West flank rear return (-595, 1417) | h 24.1 m (LoD2), 38 corners, 56 x 30 m, 781 m2 | Folded courtyard-side building around the bend, grey flat roofs | fixed: 26.3 m body and one set-back roof over the elbow |
| Śniadeckich interior tagged high (-655, 1440) | h 24.1 m (LoD2), 4 corners, 51 x 13 m, 675 m2 | Low ground/courtyard area behind the street line | not ours: tag does not describe a tall MDM block |
| Piękna north court (-666, 1174) | h 24.1 m (LoD2), 58 corners, 30 x 26 m, 541 m2 | Older-looking separate court house, shallow grey roof | not ours: across Piękna behind the west gateway |
| West gateway wing between Piękna and Koszykowa (-670, 1215) | h 24.1 m (LoD2), 31 corners, 97 x 13 m, 1247 m2 | Long six- to seven-level grey range with low hips or fall, joins the pale north gate | fixed: 24.2 m eave with a shallow raised deck |
| Institute of Mathematics, PAN (-627, 1377) | h 20.8 m (LoD2), 14 corners, 48 x 22 m, 948 m2 | Separate office façade and pale/blue-grey roof, about seven levels | not ours: Śniadeckich 8 has its own roof and street wall |
| Kamienica Domańskich (-457, 1527) | h 20.8 m (LoD2), 20 corners, 27 x 29 m, 497 m2 | Pre-war Marszałkowska 41, articulated court and shallow grey roofs | not ours: protected nineteenth-century tenement |
| Mokotowska 12 (-405, 1492) | h 20.8 m (LoD2), 13 corners, 42 x 36 m, 1047 m2 | Historic pointed block with a newer glazed cap at the Zbawiciela end | not ours: Jasieńczyka-Jabłońskiego tenement |
| East Koszykowa court frontage (-411, 1324) | h 20.8 m (LoD2), 35 corners, 30 x 18 m, 359 m2 | Independent stepped grey court range behind the south flank | not ours: separate courtyard building |
| Zbawiciela west frontage return (-496, 1577) | h 20.8 m (LoD2), 17 corners, 38 x 14 m, 491 m2 | Six to seven levels behind the colonnade, grey roof and lower court annex | fixed: 23.7 m main range and shallow 25.1 m cap |
| Nowowiejska west courtyard closure (-526, 1536) | h 20.8 m (LoD2), 20 corners, 33 x 16 m, 495 m2 | Six levels, grey roof across the south edge of the Waryńskiego yard | fixed: 22.5 m eave and 24.4 m raised deck |
| Nowowiejska west of Waryńskiego, north row (-647, 1529) | h 20.8 m (LoD2), 38 corners, 116 x 21 m, 1639 m2 | Long mixed-height flat-roof row across a separate road | not ours: outside the Waryńskiego edge of the site |
| Śniadeckich attached street row (-656, 1390) | h 20.8 m (LoD2), 43 corners, 26 x 25 m, 494 m2 | Grey-roof street range rising southwest from the open corner | not ours: beyond the modeled west return |
| Nowowiejska west of Waryńskiego, south row (-659, 1579) | h 20.8 m (LoD2), 24 corners, 114 x 21 m, 1599 m2 | Long pale housing row across the junction | not ours: outside the Waryńskiego edge of the site |
| West court behind Śniadeckich (-679, 1376) | h 20.8 m (LoD2), 19 corners, 28 x 8 m, 188 m2 | Tall slender party-wall range, grey roof | not ours: behind the Institute |
| Mokotowska upper row (-385, 1448) | h 17.5 m (LoD2), 7 corners, 22 x 14 m, 286 m2 | Older street house continuing the narrow street | not ours: beyond the square and Marszałkowska fronts |
| Koszykowa courtyard party part (-387, 1321) | h 17.5 m (OSM tag only), 14 corners, 23 x 13 m, 288 m2 | Separate eastern courtyard/party-wall range | not ours: beyond the plaza frontage |
| Piękna office (-413, 1194) | h 17.5 m (LoD2), 10 corners, 25 x 25 m, 609 m2 | Square, tall office behind NE block, mostly grey roof | not ours: separate office building |
| East court south end (-413, 1356) | h 17.5 m (LoD2), 32 corners, 34 x 17 m, 368 m2 | Lower stepped yard ranges with grey roofs | not ours: farther east beyond the plaza frontage |
| Koszykowa later courtyard overlap (-633, 1316) | h 17.5 m (OSM tag only), 38 corners, 54 x 20 m, 709 m2 | Part of the independent multi-wing courtyard west of the NW façade | not ours: belongs to the later courtyard building |
| Koszykowa later courtyard block (-655, 1311) | h 17.5 m (LoD2), 61 corners, 54 x 24 m, 865 m2 | Separate sculpted pale complex round an open court | not ours: freestanding in the west court |
| Waryńskiego hospital-side volume (-658, 1506) | h 17.5 m (LoD2), 24 corners, 19 x 39 m, 572 m2 | Short grey-roof institutional range behind the western slab | not ours: separate hospital volume |
| East candelabra part 01 (-480, 1335) | h 14.3 m (OSM tag only), 8 corners, 0 x 0 m, 0 m2 | One component of the shaft, crown or needle on this plinth | fixed: represented in the single shared candelabra mesh |
| Centre candelabra part 01 (-512, 1346) | h 14.3 m (OSM tag only), 8 corners, 0 x 0 m, 0 m2 | One component of the shaft, crown or needle on this plinth | fixed: represented in the single shared candelabra mesh |
| West candelabra part 01 (-542, 1357) | h 14.3 m (OSM tag only), 8 corners, 0 x 0 m, 0 m2 | One component of the shaft, crown or needle on this plinth | fixed: represented in the single shared candelabra mesh |
| Instytut Adama Mickiewicza (-404, 1426) | h 14.2 m (LoD2), 13 corners, 22 x 14 m, 265 m2 | Small detached grey-and-red pitched villa in the east court | not ours: the historic villa |
| Mokotowska next to the point block (-393, 1474) | h 14.2 m (LoD2), 13 corners, 14 x 23 m, 313 m2 | Short historical grey-roof frontage | not ours: separate frontage on Mokotowska |
| Mokotowska court appendage (-394, 1378) | h 14.2 m (LoD2), 19 corners, 8 x 20 m, 141 m2 | Short low yard building | not ours: behind the eastern range |
| East Koszykowa frontage (-399, 1284) | h 14.2 m (LoD2), 12 corners, 28 x 16 m, 405 m2 | Short grey-roof tenement down Koszykowa | not ours: beyond the flank |
| East court inner wing (-400, 1350) | h 14.2 m (LoD2), 26 corners, 39 x 8 m, 252 m2 | Low grey transverse yard wing | not ours: separate courtyard group |
| East inner court façade (-424, 1277) | h 14.2 m (LoD2), 27 corners, 26 x 29 m, 447 m2 | Lower grey street/yard segment beyond the red-roof block | not ours: separate eastern frontage |
| Piękna two linked ranges, east (-440, 1188) | h 14.2 m (LoD2), 11 corners, 30 x 16 m, 451 m2 | Lower grey building facing Piękna | not ours: lower row outside the gateway |
| Piękna two linked ranges, west (-463, 1190) | h 14.2 m (LoD2), 9 corners, 17 x 17 m, 276 m2 | Small lower run on Piękna behind the red-roof block | not ours: lower row outside the gateway |
| Marszałkowska 41–43 court (-473, 1505) | h 14.2 m (LoD2), 9 corners, 39 x 22 m, 807 m2 | Older ranges and light well on the Zbawiciela approach | not ours: separate pre-war tenements |
| East candelabra part 02 (-480, 1334) | h 11.0 m (OSM tag only), 25 corners, 0 x 0 m, 0 m2 | One component of the shaft, crown or needle on this plinth | fixed: represented in the single shared candelabra mesh |
| East candelabra part 03 (-480, 1335) | h 11.0 m (OSM tag only), 25 corners, 0 x 0 m, 0 m2 | One component of the shaft, crown or needle on this plinth | fixed: represented in the single shared candelabra mesh |
| East candelabra part 04 (-480, 1335) | h 11.0 m (OSM tag only), 25 corners, 0 x 0 m, 0 m2 | One component of the shaft, crown or needle on this plinth | fixed: represented in the single shared candelabra mesh |
| East candelabra part 05 (-480, 1336) | h 11.0 m (OSM tag only), 25 corners, 0 x 0 m, 0 m2 | One component of the shaft, crown or needle on this plinth | fixed: represented in the single shared candelabra mesh |
| East candelabra part 06 (-481, 1334) | h 11.0 m (OSM tag only), 25 corners, 0 x 0 m, 0 m2 | One component of the shaft, crown or needle on this plinth | fixed: represented in the single shared candelabra mesh |
| East candelabra part 07 (-481, 1335) | h 11.0 m (OSM tag only), 25 corners, 0 x 0 m, 0 m2 | One component of the shaft, crown or needle on this plinth | fixed: represented in the single shared candelabra mesh |
| East candelabra part 08 (-481, 1335) | h 11.0 m (OSM tag only), 25 corners, 0 x 0 m, 0 m2 | One component of the shaft, crown or needle on this plinth | fixed: represented in the single shared candelabra mesh |
| East candelabra part 09 (-481, 1336) | h 11.0 m (OSM tag only), 25 corners, 0 x 0 m, 0 m2 | One component of the shaft, crown or needle on this plinth | fixed: represented in the single shared candelabra mesh |
| Centre candelabra part 02 (-511, 1345) | h 11.0 m (OSM tag only), 25 corners, 0 x 0 m, 0 m2 | One component of the shaft, crown or needle on this plinth | fixed: represented in the single shared candelabra mesh |
| Centre candelabra part 03 (-511, 1346) | h 11.0 m (OSM tag only), 25 corners, 0 x 0 m, 0 m2 | One component of the shaft, crown or needle on this plinth | fixed: represented in the single shared candelabra mesh |
| Centre candelabra part 04 (-511, 1347) | h 11.0 m (OSM tag only), 25 corners, 0 x 0 m, 0 m2 | One component of the shaft, crown or needle on this plinth | fixed: represented in the single shared candelabra mesh |
| Centre candelabra part 05 (-511, 1347) | h 11.0 m (OSM tag only), 25 corners, 0 x 0 m, 0 m2 | One component of the shaft, crown or needle on this plinth | fixed: represented in the single shared candelabra mesh |
| Centre candelabra part 06 (-512, 1345) | h 11.0 m (OSM tag only), 25 corners, 0 x 0 m, 0 m2 | One component of the shaft, crown or needle on this plinth | fixed: represented in the single shared candelabra mesh |
| Centre candelabra part 07 (-512, 1346) | h 11.0 m (OSM tag only), 25 corners, 0 x 0 m, 0 m2 | One component of the shaft, crown or needle on this plinth | fixed: represented in the single shared candelabra mesh |
| Centre candelabra part 08 (-512, 1346) | h 11.0 m (OSM tag only), 25 corners, 0 x 0 m, 0 m2 | One component of the shaft, crown or needle on this plinth | fixed: represented in the single shared candelabra mesh |
| Centre candelabra part 09 (-512, 1347) | h 11.0 m (OSM tag only), 25 corners, 0 x 0 m, 0 m2 | One component of the shaft, crown or needle on this plinth | fixed: represented in the single shared candelabra mesh |
| West candelabra part 02 (-541, 1357) | h 11.0 m (OSM tag only), 25 corners, 0 x 0 m, 0 m2 | One component of the shaft, crown or needle on this plinth | fixed: represented in the single shared candelabra mesh |
| West candelabra part 03 (-541, 1358) | h 11.0 m (OSM tag only), 25 corners, 0 x 0 m, 0 m2 | One component of the shaft, crown or needle on this plinth | fixed: represented in the single shared candelabra mesh |
| West candelabra part 04 (-542, 1357) | h 11.0 m (OSM tag only), 25 corners, 0 x 0 m, 0 m2 | One component of the shaft, crown or needle on this plinth | fixed: represented in the single shared candelabra mesh |
| West candelabra part 05 (-542, 1357) | h 11.0 m (OSM tag only), 25 corners, 0 x 0 m, 0 m2 | One component of the shaft, crown or needle on this plinth | fixed: represented in the single shared candelabra mesh |
| West candelabra part 06 (-542, 1358) | h 11.0 m (OSM tag only), 25 corners, 0 x 0 m, 0 m2 | One component of the shaft, crown or needle on this plinth | fixed: represented in the single shared candelabra mesh |
| West candelabra part 07 (-542, 1358) | h 11.0 m (OSM tag only), 25 corners, 0 x 0 m, 0 m2 | One component of the shaft, crown or needle on this plinth | fixed: represented in the single shared candelabra mesh |
| West candelabra part 08 (-543, 1357) | h 11.0 m (OSM tag only), 25 corners, 0 x 0 m, 0 m2 | One component of the shaft, crown or needle on this plinth | fixed: represented in the single shared candelabra mesh |
| West candelabra part 09 (-543, 1358) | h 11.0 m (OSM tag only), 25 corners, 0 x 0 m, 0 m2 | One component of the shaft, crown or needle on this plinth | fixed: represented in the single shared candelabra mesh |
| NE inside office (-427, 1227) | h 10.9 m (LoD2), 24 corners, 56 x 17 m, 685 m2 | Longer low grey flat roof behind the NE block | not ours: its own office structure |
| West Marszałkowska rear gallery (-493, 1453) | h 10.9 m (LoD2), 11 corners, 96 x 4 m, 299 m2 | Continuous grey low gallery roof on the courtyard side | fixed: 12.5 m terrace behind the tall wing |
| East candelabra part 10 (-480, 1335) | h 10.8 m (OSM tag only), 24 corners, 1 x 1 m, 1 m2 | One component of the shaft, crown or needle on this plinth | fixed: represented in the single shared candelabra mesh |
| Centre candelabra part 10 (-512, 1346) | h 10.8 m (OSM tag only), 24 corners, 1 x 1 m, 1 m2 | One component of the shaft, crown or needle on this plinth | fixed: represented in the single shared candelabra mesh |
| West candelabra part 10 (-542, 1357) | h 10.8 m (OSM tag only), 24 corners, 1 x 1 m, 1 m2 | One component of the shaft, crown or needle on this plinth | fixed: represented in the single shared candelabra mesh |
| East candelabra part 11 (-480, 1334) | h 10.2 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | One component of the shaft, crown or needle on this plinth | fixed: represented in the single shared candelabra mesh |
| East candelabra part 12 (-480, 1335) | h 10.2 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | One component of the shaft, crown or needle on this plinth | fixed: represented in the single shared candelabra mesh |
| East candelabra part 13 (-480, 1335) | h 10.2 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | One component of the shaft, crown or needle on this plinth | fixed: represented in the single shared candelabra mesh |
| East candelabra part 14 (-480, 1335) | h 10.2 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | One component of the shaft, crown or needle on this plinth | fixed: represented in the single shared candelabra mesh |
| East candelabra part 15 (-481, 1334) | h 10.2 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | One component of the shaft, crown or needle on this plinth | fixed: represented in the single shared candelabra mesh |
| East candelabra part 16 (-481, 1335) | h 10.2 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | One component of the shaft, crown or needle on this plinth | fixed: represented in the single shared candelabra mesh |
| East candelabra part 17 (-481, 1335) | h 10.2 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | One component of the shaft, crown or needle on this plinth | fixed: represented in the single shared candelabra mesh |
| East candelabra part 18 (-481, 1336) | h 10.2 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | One component of the shaft, crown or needle on this plinth | fixed: represented in the single shared candelabra mesh |
| Centre candelabra part 11 (-511, 1346) | h 10.2 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | One component of the shaft, crown or needle on this plinth | fixed: represented in the single shared candelabra mesh |
| Centre candelabra part 12 (-511, 1346) | h 10.2 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | One component of the shaft, crown or needle on this plinth | fixed: represented in the single shared candelabra mesh |
| Centre candelabra part 13 (-511, 1346) | h 10.2 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | One component of the shaft, crown or needle on this plinth | fixed: represented in the single shared candelabra mesh |
| Centre candelabra part 14 (-511, 1347) | h 10.2 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | One component of the shaft, crown or needle on this plinth | fixed: represented in the single shared candelabra mesh |
| Centre candelabra part 15 (-512, 1346) | h 10.2 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | One component of the shaft, crown or needle on this plinth | fixed: represented in the single shared candelabra mesh |
| Centre candelabra part 16 (-512, 1346) | h 10.2 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | One component of the shaft, crown or needle on this plinth | fixed: represented in the single shared candelabra mesh |
| Centre candelabra part 17 (-512, 1346) | h 10.2 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | One component of the shaft, crown or needle on this plinth | fixed: represented in the single shared candelabra mesh |
| Centre candelabra part 18 (-512, 1347) | h 10.2 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | One component of the shaft, crown or needle on this plinth | fixed: represented in the single shared candelabra mesh |
| West candelabra part 11 (-541, 1358) | h 10.2 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | One component of the shaft, crown or needle on this plinth | fixed: represented in the single shared candelabra mesh |
| West candelabra part 12 (-542, 1357) | h 10.2 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | One component of the shaft, crown or needle on this plinth | fixed: represented in the single shared candelabra mesh |
| West candelabra part 13 (-542, 1357) | h 10.2 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | One component of the shaft, crown or needle on this plinth | fixed: represented in the single shared candelabra mesh |
| West candelabra part 14 (-542, 1357) | h 10.2 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | One component of the shaft, crown or needle on this plinth | fixed: represented in the single shared candelabra mesh |
| West candelabra part 15 (-542, 1358) | h 10.2 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | One component of the shaft, crown or needle on this plinth | fixed: represented in the single shared candelabra mesh |
| West candelabra part 16 (-542, 1358) | h 10.2 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | One component of the shaft, crown or needle on this plinth | fixed: represented in the single shared candelabra mesh |
| West candelabra part 17 (-543, 1357) | h 10.2 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | One component of the shaft, crown or needle on this plinth | fixed: represented in the single shared candelabra mesh |
| West candelabra part 18 (-543, 1358) | h 10.2 m (OSM tag only), 4 corners, 0 x 0 m, 0 m2 | One component of the shaft, crown or needle on this plinth | fixed: represented in the single shared candelabra mesh |
| East candelabra part 19 (-480, 1335) | h 10.0 m (OSM tag only), 8 corners, 1 x 1 m, 0 m2 | One component of the shaft, crown or needle on this plinth | fixed: represented in the single shared candelabra mesh |
| Centre candelabra part 19 (-512, 1346) | h 10.0 m (OSM tag only), 8 corners, 1 x 1 m, 1 m2 | One component of the shaft, crown or needle on this plinth | fixed: represented in the single shared candelabra mesh |
| West candelabra part 19 (-542, 1358) | h 10.0 m (OSM tag only), 8 corners, 1 x 1 m, 0 m2 | One component of the shaft, crown or needle on this plinth | fixed: represented in the single shared candelabra mesh |
| Marszałkowska 55/73 north approach | OSM bbox centred −628.3, 1130.5, 27.4 m; LoD2 ridge 30.6 m | Tall side range running north away from the west gate; green edging and flat grey roof | fixed: 29.6 m wall and set-back grey strip |
| Piękna 28/34 north range | Neither input has the long range east of the NE gate | Nine levels grouped over a taller shop base, flat grey upper deck with a shallow step and a rear jog | fixed: 29.4 m body and shallow upper deck aligned to the gateway |
| Koszykowa 53 west wing | OSM bbox centred −676.6, 1267.2, 20.8 m; LoD2 roof up to 25 m | Six to seven levels with low L-shaped grey roof back from the ring | fixed: 24.6 m main block and roof step |
| NE central deck, two pavilions and south rear return | One connected LoD2 run at −464.2, 1250.5 spans the red block and the first east return | Flat red central deck with short higher bookends; grey roof on lower linked east return | fixed: separate height and roof at the return; replace the shared LoD2 run |
| NE low rear gallery | Low part shares the tall outline’s south vertex; the eastern LoD2 run includes its roof | Narrow parallel grey canopy behind the red slab between the end pavilions | fixed: 11.8 m lower roof and one red-roof shell |
| NW two end pavilions and rear wing | LoD2 run centre −608.7, 1289.1 lies beyond the mapped front strip; low secondary run at −612.6, 1288.6 | Two stepped end roofs about one level above the grey slab; narrow low roof in the rear | fixed: replace both runs and model the low rear wing separately |
| Hotel inner court and low restaurant | GUGiK lower run at −518.5, 1414.3 | Lower inset roof with a pale shallow hip in the open yard, below the hotel and two side ranges | fixed: retain the void around a 12 m restaurant with shallow hip |
| Hotel west base apron / SW corner pub pavilion | Low GUGiK run at −541.2, 1400.3 | Green-framed corner pub pavilion ("U Szwejka", Plac Konstytucji 1) with white/striped awning roof wrapping the west/NW corner of Hotel MDM (`mdm_h090/h135/h180`, `ZTXz_h135/h180`); no pavilion on the SE gate corner | fixed: parody pavilion `U SZWAGRA` (L-shaped, 3.6 m high, striped green-and-white awning, lit pub glazing, collider) in `mdm_square.gd` |
| East Marszałkowska rear gallery | GUGiK low run centred −424.8, 1429.1 | Long low grey rear terrace, mirroring the lower west gallery | fixed: 8.9 m east rear gallery |
| Marszałkowska south-wing arcade roofs | Main outlines follow the upper street walls | Long flat entablatures over recessed colonnades on both faces of narrow Marszałkowska | fixed: both recessed ground-level volumes |
| West return and PAN junction | OSM splits the west flank and the folded return across two rings; shared LoD2 run has centre −610.6, 1404.3 | Both rise around the bend west of the square; PAN to the northwest has its own roof | fixed: replace the shared return run; leave PAN outside |
| Zbawiciela east rim | Original MDM zone included OSM bbox at −368.6, 1596.8, h 24.1 m | Curved east-side MDM block with a grey terrace/cap, behind the plaza-side colonnade | fixed: 25.4 m body with raised 26.8 m roof band |
| Zbawiciela northeast neighbour | Original MDM zone included the 30.7 m tag at −370.2, 1518.6 | Separate older frontage east of Mokotowska, with a raised corner | not ours: independent of the paired Marszałkowska wings |
| Church west spire | Original MDM zone included the 76 m tag at −426.8, 1621.6 | Green western spire of the Church of the Holiest Saviour | not ours: church landmark |
| Church east spire | Original MDM zone included the 76 m tag at −408.9, 1621.8 | Green eastern spire of the Church of the Holiest Saviour | not ours: church landmark |
| Zbawiciela colonnade roofs | Separate 7.6 m OSM roof parts around the roundabout | Low curved roofs on Tuscan columns in front of the blocks | match: handled by the existing Zbawiciela colonnade site |

## 3. Facade, base to top

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| East long wall and Koszykowa corner | Plac Konstytucji | 270 | refs/mdm_gates/street/map_1074919837398196.jpg | yes | Repeated glazed shop bays between heavy masonry supports and a low mezzanine row |
| West long wall and Śniadeckich corner | Plac Konstytucji and Waryńskiego | 90 | refs/mdm_west/street/map_1172410082147361.jpg | yes | Square-headed shop openings under a continuous stone beam, with lit fascias and dark upper rows |
| North gateways | Piękna and upper Marszałkowska | 0 | refs/mdm_piekna/street/map_131113229160066.jpg | yes | Three tall round-headed openings below the squared gateway pavilion |
| South closure and hotel corner | Plac Konstytucji and lower Marszałkowska | 180 | refs/mdm_north/street/map_1095850190054357.jpg, refs/mdm_south/street/map_817354557149012.jpg | yes | Projecting hotel and east head block, shop glass on the square and paving steps under the corner portico |
| West colonnade | lower Marszałkowska | 90 | refs/mdm_marszalkowska/street/map_147234697420417.jpg | yes | Left of the northbound view, paired supports and a raised arcade walk continue from Hotel MDM |
| East colonnade and terminal pavilion | lower Marszałkowska | 270 | refs/mdm_marszalkowska/street/map_1063616151818935.jpg, refs/mdm_marszalkowska/street/map_147234697420417.jpg | yes | Paired pilasters, recessed shop glazing and stone steps under a straight beam, capped by an end pavilion in the lengthwise view |
| Waryńskiego long run | Waryńskiego | 270 | refs/mdm_warynskiego_front/street/map_1777571737004623.jpg, refs/mdm_warynskiego_front/street/map_29794807836876695.jpg | yes | Repeated tall upper bays over ground-floor shops, with separate storefronts visible after dark |
| Piękna and Koszykowa wings | Piękna and Koszykowa | 180 | refs/mdm_piekna/street/map_597791558420736.jpg | no | Rusticated bases and repeated sash windows on the return wing |
| South-west return | Nowowiejska and Waryńskiego | 180 | refs/mdm_nowowiejska/street/map_2266160530220616.jpg | no | Narrow shop fronts below dense sash rows, with a visible masonry return at the junction |
| Zbawiciela approach | Nowowiejska, Wyzwolenia and Plac Zbawiciela | 270 | refs/mdm_zbawiciela_approach/street/map_1943262889715794.jpg | yes | Curving masonry fronts and ground-floor openings where the street fans out toward the roundabout |

The street elevation schedules in `MDM_STREETS` record 65 exposed runs from the local street photographs and orbits. Each `kit_rhythm` list is read from left to right while facing the elevation. Paired sash groups on the long square and Marszałkowska fronts count as a single architectural bay, with two panes per row. Negative values reserve blank wall slots. The rear and courtyard walls use the same cream plaster with one tall window in each 3.2 m bay and each 3.2 m storey. The shared stone shader draws these windows on the wall faces.

The sand-coloured base has horizontal rustication, broad masonry between shop windows, a small mezzanine row and a string course. Tall cream upper walls have thin sill bands and darker recessed panels. Window frames are dark bronze-grey. The most prominent fronts use dressed casements among the repeated rows. Some secondary stacks use the shared stone shader with one framed stack per measured bay to preserve the count within budget. Low projecting iron balconies belong to the individual bays documented in the facade schedule.

The square-facing north gateways carry round-headed shop openings, three per front, below four pairs of colossal pale pilasters framing three paired-window bays and a patinated green copper cornice (`J4NNP-t_s0ihfMhT7gWqfg_h315.jpg`, `mdm_h000.png`). Both long square fronts (`east_square`, Plac Konstytucji 6, and `west_square`, Plac Konstytucji 5) carry full-length 1.8 m deep square-headed ground-floor porticos (`J4NNP_h045..h180`, `ZTXz_h270/h315`) and third-floor pale stone balustrades. The two southern Marszałkowska colonnades have paired narrow pilasters at the piers, deep recesses, straight entablatures and pale stone steps. Both south gate fronts (`hotel` and `southeast_gate`) use seven paired recessed window bays between wide pale stone pilasters, dark iron balconettes on floors 1–4, and a continuous belt course under the top floor (`ZTXz_h090/h135/h180`).

Use a deep stone cornice and a shallow parapet on the main elevations. Small punched windows and low finials articulate the existing attic pavilions. Keep their roof levels and footprints from Phase 1.

Plac Zbawiciela's two MDM blocks use four taller residential courses and a small attic row.
The shop rhythm and cornice tie into the terraces, whose geometry and recessed square-facing
shops belong to `zbawiciela_plac`.

| Side | Faces | View | Photo | Hero | Shows |
| --- | --- | --- | --- | --- | --- |
| Zbawiciela west north face | Below Nowowiejska | 180 | refs/zbp_r2_nowowiejska/streetview/0mkP_9LdjaWa-DUQL15FPg_h172.jpg | yes | Eleven upper bays with wider centres, lamps and wide shop windows in the rusticated base |
| Zbawiciela west end | Arcade on the square and its near return | 90 | refs/zbp_w/street/map_205195872033614.jpg | yes | Round arch at the arcade juncture and first taller casements |
| Zbawiciela east north face | Aleja Wyzwolenia | 180 | refs/zbp_e/street/map_1212942329273166.jpg | yes | Round-headed shop openings around the terrace return and four upper courses |
| Zbawiciela east sweep | Curved square frontage | 270 | refs/zbp_e/street/map_1653926638399971.jpg | yes | Recessed shop windows in the arcade below three groups of punched casements |
| Zbawiciela east south return | Marszałkowska opposite the church | 270 | refs/zbp_r2_marszalkowska/streetview/D6Rug4okzEGTGRLwWvNJ7g_h105.jpg | yes | Arcade end arch and flat-headed shops beyond it on the return |

## 4. Roof

The NE roof is dark red sheet (`#7d3b36`) with short capped end pavilions. The long NW range is dark slate grey, the two northern gateway decks are dark grey behind pale stone cornices with green coping, and the pale eastern flank has a silver-grey cover. The Hotel MDM roof is charcoal with green copper edging near its Marszałkowska corner. The southern wings and the west returns are grey. Each side of the hotel court runs at a different height, with a low hipped restaurant. The 3D top views show open courts, roof steps and scattered small roof service structures.

## 5. Colour and material

| Part | Colour | Material code |
| --- | --- | --- |
| Upper wall | cream plaster `#e6dfcc` | M_STONE, M_MONUMENT on measured window panels |
| Stone base accent | sandstone `#cdb98d` | M_STONE |
| Window frames | shaded dark bronze `#554c42` | M_STONE frame and M_PANE glass |
| Piers and trim | pale stone `#d3c39a`, `#ece4d0` | M_STONE |
| Shop glass and fascia | warm grey glass, dark bronze fascia | M_PANE and M_PAVILION glass, M_STONE fascia |
| Roofs | red sheet, graphite membrane, silver-grey and copper green | M_STONE |
| Candelabra | warm Radków sandstone `#c6b692` / `#cfc09d`, darker granite steps `#9d9074`, patinated green iron `#2f5946`, green glowing lanterns | shared fixture material, `_mark_head`, `CANDELABRA_GLOW` |
| SW corner pavilion (`U SZWAGRA`) | dark-green dado/frame `#1f5033`/`#1a432b`, green-and-white striped awning `#215d37`/`#f2efe6`, pale roof `#dcd8cc`, warm pub glass | `Models.material()` (`LIT_WINDOW`, `LIT_SIGN`) in `mdm_square.gd` |

## 6. Ground

The three plinth centres in game metres are west (−542.10, 1357.49), centre (−511.55, 1346.17) and east (−480.42, 1334.89). Those are the centres of the mapped crown parts; the north-up view confirms all three occupy the south cross-axis. Each stepped octagonal plinth blocks the car. The beam and stone supports define the arcade recesses along Marszałkowska and both long sides of the square. The `mdm_square.gd` place script dresses the central parking island, the east candelabra parking pocket and the Hotel MDM forecourt with warm granite paver pads, crisp white painted 2.5 × 5 m bay dividers, 19 chunky cylindrical stone bollards along the central island kerbs, two parkomaty, and ~60 varied pushable parked cars via `SoftThings.add_parked` (clear of every carriageway, service aisle, tram track, candelabra plinth and existing car). The SW corner pub pavilion (`U SZWAGRA`) wraps Hotel MDM's west/NW corner with a solid `StaticBody3D` collider (`landmark`).

## 7. Detail level and budget

L3 triangle budget 19300 since 23 December 2026 (exception: twenty-two blocks that a reel sees from above; 16,073 measured: roof windows and flues on every deck, the two standing arcades and the yard walls). Before that 8000. The signed Phase 1 shell measures 1,354 triangles before its original facade. The Phase 2 estimate below includes new structural trim, the normalized stone panels on secondary fronts, pier bodies, parapets and finials in the base allowance. The shared candelabra mesh retains its separate 600-triangle limit. The square dressing (`mdm_square.gd`: SW corner pavilion, parking bays, stone bollards and parkomaty) lives in `Places.TABLE` with its own budget (`2400` tris, measured `1726` tris, `0` own draw calls).

```sh
python3 -I tools/facade_budget.py casement:166 panes:945 shade:285 lesenes:1:90 balcony_run:22 shop_band:40:5 gateway:6 --base=3370 --budget=8000
```

The Phase 2 mesh measured 7,920 triangles. The courtyard shader replaced 358 pane quads, bringing it to 7,204 triangles. The first night refit measured 7,812 triangles, and the Plac Zbawiciela frontage refit stood at 7,990 triangles. Pass A (18 December 2026) removed redundant secondary-wing rustication, ledges, lamp stems and roof-back pinnacles before adding the NE block recessed arcade, continuous NW arcade, Hotel MDM and SE gate paired pilaster bays with iron balconettes and belt courses, and north gate twin colossal pilasters and copper cornices, bringing `mdm` to 7,332 triangles (budget 8,000, 0 defects).

## 8. Night and hours

Night check: refs/mdm_west/street/map_1172410082147361.jpg 2026-12-07

Driven2574's Mapillary photo at 16:57 on 28 November 2026 shows a line of lit shops below dark residential rows. Grobin's wet-night photo from 18 January 2020 (`refs/mdm_east/street/map_1624331607956696.jpg`) shows candelabra lanterns and bright ground-floor glass against dark stone. F's 18 December 2026 night photo (not stored locally; specs from F's notes) confirms the roof `"MDM"` neon is warm orange (`MDM_ORANGE`), the `"HOTEL"` neon runs vertically on the Hotel MDM corner block, the candelabra lanterns glow green, and the corner pub pavilion has lit windows under a green-and-white striped awning. The [Hotel MDM night facade photo](https://www.hotelmdm.com.pl/) shows the warmer lobby and adjacent café glazing under the illuminated signs.

Small Polish parody signs borrow the street-level scale and colours of the joint neon scheme for MDM and Marszałkowska. [Museum of Warsaw neon history](https://api.muzeumwarszawy.pl/pl/teksty/interpretacje/warszawa-rozswietlona-neony-19551980)

Family: residential grid / screens and shop glass

Profile: flats_warm for housing, hotel_grid for the hotel

Residential and hotel glazing thins in the small hours. Street kit panes use the named profiles, and the repeated upper street panels use the shared shader's sparse warm rooms. The courtyard grid uses the `flats_warm` schedule and groups two adjacent bays per flat.

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | Shop band to 6.1 m on the square, street corners, lower Marszałkowska and Waryńskiego | Warm white and amber, occasional cool white, dark fascia | Dusk to dawn, with a seeded mix targeting 90% lit | `kit_shop_band` with bright `M_PAVILION` glazing |
| lobby | Shop glass to 5.13 m behind the east/west square and Marszałkowska colonnades and taller glass at Hotel MDM | Warm white with amber accents and occasional cool glass | Dusk to dawn | `kit_lobby` behind the stone frontage |
| lobby | SW corner pub pavilion (`U SZWAGRA`) windows and under-awning lamps | Warm amber-gold glazing and warm bulbs | Dusk to dawn | `Models.LIT_WINDOW` and `Models.LIT_SIGN` in `mdm_square.gd` |
| edges | Arcade ceilings on both square sides and down both sides of Marszałkowska | Amber-lit soffit and one warm-white hanging lamp per bay | Dusk to dawn | existing `M_LAMP` on the soffit and fittings |
| lobby | Glazed inner openings of the north gateway arches | Warm white glazing, amber at the arch head and a warm-white pendant | Dusk to dawn | `kit_gateway`, `kit_lobby` and `M_LAMP` |
| flood | Footways and arcade floors in front of the square and Marszałkowska shops | Warm strips feathered at each end and across the footway | Dusk to dawn, visible on wet paving | warm channel of the existing `lights.bin` bake |
| letters | Ground-floor fascias on the square, Marszałkowska and `U SZWAGRA` pavilion | Peach, red, mint, cream-gold and cool white | Visible by day and brightest after dark | shop words in the existing landmark Neon batch |
| crown | candelabra lanterns on the south islands | luminous green (`CANDELABRA_GLOW` `0.28, 0.96, 0.48`) | dusk to dawn | existing fixture mesh with `_mark_head` and shared lamp halo |
| letters | MDM roof (east parapet), vertical HOTEL (NE corner), HOTEL MDM (east entry); BYDŁO and XIAOMY roof signs | warm orange MDM (`MDM_ORANGE`), red vertical HOTEL and HOTEL MDM, silver BYDŁO, orange XIAOMY | dusk to dawn in game | existing Neon.place |
| lobby | Nowowiejska and Wyzwolenia returns at Plac Zbawiciela | Amber | Late trade and glazed entrances through the night | `kit_lobby` under arches, `kit_panes` with `retail_podium` on straight fronts |

By day and in rain: Low western sun warms the east square fronts and picks out the limestone cornices. Ground-floor glass reads as grey-blue glazing by day. After dark the warm shop band, arcade light and corner pub windows run along the wet streets, with green candelabra lanterns, warm-orange MDM roof letters and vertical red HOTEL letters above.

The west inner end at Plac Zbawiciela meets the separate colonnade site. This pass treats the exposed Nowowiejska and Wyzwolenia runs and the open eastern sweep.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| shell | polygon walls with local setbacks | 22–32 m | survey footprints | M_STONE | cream-plaster apartment ranges |
| roofs | decks, terminal pavilions, green copper north-gate cornices | 0.5–2.4 m steps | outer corners and court wings | M_STONE | stepped skyline, red east roof and green north-gate caps |
| arcade | inset straight-headed colonnades | 1.8 m deep on square, 2.9 m on Marszałkowska, 5.8 m tall | east & west square fronts and Marszałkowska wings | M_STONE | open shaded ground floor |
| stone base | kit joints, ledges, masonry piers and shopfronts | about 9.5 m to the main course | plaza and facing streets | M_STONE, M_PANE and M_PAVILION | sand-coloured street-level stone and tall shop glass |
| courtyard gallery | separate low grey ranges | 8.9–12.5 m | behind the long runs | M_STONE | lower roof terraces |
| candelabras | stepped sandstone plinth, pedestal, tapering fluted shaft and eight-arm verdigris iron crown with needle | 18.95 m in the model | three south pavement islands | shared fixture mesh | mapped monuments and green-glowing lantern heads |
| signs | warm-orange MDM roof neon, vertical HOTEL corner neon, HOTEL MDM entry, U SZWAGRA fascia, BYDŁO/XIAOMY and six shop words | widths 1.6–11.5 m | hotel, SW pavilion, east gate, square shops and Marszałkowska | shared neon quad | night identity |
| pavilion | L-shaped green corner pub (`U SZWAGRA`) with green-and-white striped sloped awning and collider | 8.4 × 3.4 m + 12.6 × 3.4 m, 3.6 m high | SW corner wrapping Hotel MDM (`-545, 1393..1410`) | `Models.material()` (`mdm_square.gd`) | parody of U Szwejka with lit pub glazing |
| parking | granite paver pads, white painted 2.5 × 5 m bays, 19 stone bollards, 2 parkomaty and ~60 pushable parked cars | central island, east pocket & hotel forecourt | Plac Konstytucji surface car parks | `Models.material()` + `SoftThings.add_parked` (`mdm_square.gd`) | real square parking without blocking any lane |

## Pass C, the reel frame (23 December 2026)

Seen from above through F's camera and compared with the 3D view (refs/mdm_frame/3dtiles/mdm_frame_frame.png):

- The two arcades of lower Marszałkowska are not recesses: a terrace on paired square piers stands 7.0 to 7.2 m out from the wall as far as the end pavilions, its deck at 9.75 m with a stone parapet. The upper wall stands behind it with its own shop band.
- The roofs carry roof windows and dark flues, shaken off a 3.1 m grid by their own spot. Roof grey `#6b6e74`, red deck `#84433f`. The green strips on the north gates were copper edging, not roof.
- The yard sides of the west blocks are ochre plaster (`#c6a07f`, low galleries `#bd9470`).
- The square's trees, slabs and tram bed are `tools/mdm_square_ground.py`; its tents, people, kiosks, paving pattern and parked cars are `game/scripts/mdm_life.gd`.
