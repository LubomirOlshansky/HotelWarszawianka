# Deloitte House / Atrium Garden

## 1. Identity

The 2009 Skanska office at Aleja Jana Pawła II 19, also known as Atrium Garden,
steps from a long nine-level stone wing to the glazed north range with fourteen office floors
above ground level. A narrower
rear return frames a flat glazed atrium roof. The street deck has a distinct reddish terrace.
[Developer’s opening announcement](https://www.skanska.com/pl/en/press-releases/2009/opening-of-deloitte-house-developed-by-skanska4),
[Structural engineer’s project page](https://bartels.pl/en/projekty/atrium-city-warszawa-2/),
[Owner’s floor schedule](https://deka-stars-poland.pl/factsheets/Deka_Factsheet_Booklet_Warschau_2024_Web.pdf#page=4)

## 2. Massing

Use the named Deloitte House outline, about 68 × 36 m. The model frame starts at (−1852, −74),
with east (0.968, −0.251) and north at negative v. The low range is about nine levels
including ground (9 × 3.7 ≈ 33 m). The fourteen office floors above the ground level give an
initial range of roughly 52–55 m. The OSM heights and relative rise of the two roofs set the
main deck at 52.4 m, the west return at 50.8 m and the plant crown at 55.4 m.

3D check: refs/deloitte_house/3dtiles/deloitte_house_top.png 2026-12-01

The block survey uses `python3 -I tools/massing_parts.py -1912,-176,-1775,20 --heights`.
The supplied image metadata dates the render to 2026-12-04.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Part at -1871, -163 | h 94.0 m (LoD2), 23 corners, 14 x 14 m, 162 m² | Upper part of the Westin mass at the edge of the orbits | not ours: existing jp2_21 site |
| Part at -1867, -170 | h 86.0 m (LoD2), 19 corners, 25 x 17 m, 352 m² | Westin tower and its roof bands | not ours: existing jp2_21 site |
| Part at -1864, -152 | h 79.0 m (LoD2), 11 corners, 37 x 19 m, 629 m² | Westin’s high flank across the north service drive | not ours: existing jp2_21 site |
| Part at -1881, -165 | h 79.0 m (OSM tag only), 12 corners, 21 x 18 m, 295 m² | Westin’s western upper wing | not ours: existing jp2_21 site |
| Part at -1829, -2 | h 60.0 m (OSM tag only), 4 corners, 42 x 22 m, 879 m² | Higher roof part on the next glass office south | not ours: Wise Point |
| Part at -1829, -1 | h 55.0 m (OSM tag only), 10 corners, 49 x 29 m, 1291 m² | Lower body of the next glass office south | not ours: Wise Point |
| Part at -1859, -101 | h 55.0 m (OSM tag only), 9 corners, 36 x 13 m, 395 m² | Full-width fourteen-level north range, upper dark glass and pale flat roof | fixed: 52.4 m deck and raised equipment to 55.4 m |
| Part at -1904, -61 | h 54.0 m (LoD2), 8 corners, 40 x 12 m, 488 m² | Tall pale housing slab west of the office; the raised roof section belongs to the slab | not ours: west housing |
| Part at -1868, -83 | h 52.0 m (OSM tag only), 6 corners, 26 x 12 m, 310 m² | Narrow west return with a pale deck and rows of rooftop plant, a step lower than the north head | fixed: set roof to 50.8 m |
| Part at -1903, -58 | h 51.0 m (LoD2), 19 corners, 86 x 15 m, 1298 m² | Tall pale housing slab west of the office; the raised roof section belongs to the slab | not ours: west housing |
| Part at -1847, -107 | h 40.0 m (OSM tag only), 7 corners, 14 x 11 m, 3 m² | No independent building volume in the view | fixed: represented by its parent mass |
| Part at -1856, -49 | h 33.0 m (OSM tag only), 6 corners, 20 x 17 m, 258 m² | Low stepped mechanical block on south-west roof | fixed: plant at 36.5 m above pavement |
| Part at -1822, -18 | h 30.0 m (OSM tag only), 7 corners, 34 x 9 m, 12 m² | Thin side fragment of the next glass office | not ours: Wise Point |
| Part at -1844, -41 | h 30.0 m (OSM tag only), 4 corners, 9 x 0 m, 1 m² | No independent building volume in the view | fixed: represented by its parent mass |
| Part at -1848, -57 | h 30.0 m (OSM tag only), 11 corners, 55 x 36 m, 1733 m² | Broad nine-level street wing with flat roof, rust terrace and blue atrium light behind its street roof | fixed: eave at 33.0 m |
| Part at -1871, -94 | h 30.0 m (OSM tag only), 7 corners, 31 x 19 m, 6 m² | No independent building volume in the view | fixed: represented by its parent mass |
| Part at -1849, 4 | h 20.8 m (OSM tag only), 6 corners, 17 x 16 m, 246 m² | Low west part of the next office beyond the drive | not ours: Wise Point |
| Part at -1875, -150 | h 10.0 m (OSM tag only), 15 corners, 41 x 24 m, 685 m² | Westin’s low base and adjoining volumes across the north drive | not ours: existing hotel parcel |
| Part at -1829, -40 | h 3.5 m (OSM tag only), 4 corners, 4 x 2 m, 6 m² | Small freestanding pavement element below the survey scale | not ours: outside the office envelope |
| Part at -1902, -17 | h 2.5 m (OSM tag only), 4 corners, 2 x 2 m, 5 m² | Small freestanding pavement element below the survey scale | not ours: outside the office envelope |
| Glazed atrium and terrace | Within low wing footprint | Flat long blue roof beside a muted reddish flat street terrace | fixed: separate both colours and keep the skylight slightly raised |
| Upper plant bank | Within mapped height of the north and west ranges | Pale boxes and vents on the two upper decks | fixed: group the largest plant faces into boxes |
| Q22 and PZU Tower | Separate towers east of the avenue | Tall glass neighbours in the wider street pictures | not ours: existing q22 and pzu sites |

## 3. Facade

On the low avenue face, count six major window fields. The end fields are wider and the
central darker glazing is split into four ([1.4,1,1,1,1,1.6]). Run `kit_ribbon` and `kit_rhythm`
through eight rows above the retail line. Put cool grey backing strips behind the four
central fields, stopping below the uppermost row. The tall avenue end is a narrow glazed slot plus one
wide stack of ribbons `[0.7,2]`, changing to a single dark curtain field on the top four to
five floors. The south return reads as three narrow groups plus a wide central field
(`[1,1,1.7,1]`). Along the north side use `[1.4,1,1,1,1.4]` with a wider seam where the
western return steps back. The north service ground and some north bays are screened by Westin
in face166. Keep the west and atrium walls on a plainer grid. The plan pairs `kit_ribbon` and
`kit_curtain`; the broad plain glazing at ground uses `kit_shopfront`, with a lighter `kit_shop_band` on the south return and a lobby panel on the avenue.
Leave the roofline free of real company names.

## 4. Roof

`deloitte_house_top.png` shows a pale flat north deck, a separate pale mechanical bank above
the lower west return, and a long blue glass roof in the notch. The low wing has a reddish
terrace along the avenue, grey membrane to its south, and a stepped block of grey plant at its
south-west end. Keep the glazed atrium roof between the stone avenue range and the rear return.

## 5. Colour and material

Pale grey stone `#adaaa7`, deep cool grey accent `#5f666e` and charcoal mullions `#343c46`.
Blue-grey tower glass `#485664`, blue-green roof glass `#456472`, pale concrete on the upper roof `#9a9b98`, lower membrane
`#59585a` and muted brick `#795b56` on the terrace. Use M_STONE for Phase 1 masses and M_PANE
or M_PAVILION for glazed details during the facade pass.

## 6. Ground

Use the mapped pavement grade and the building perimeter for collisions. Retail bays and
the main recessed lobby face the avenue. The drives toward Westin and Wise Point stay open.
Use the building’s Atrium Garden name on its card and fictional lettering if needed.

## 7. Night and hours

Night check: no night photo (the identified exterior image is an unverified dusk listing and the downloadable street photos show daylight), family default

Family: office tower

Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | recessed avenue entrance beside the tall seam | warm neutral | dusk to dawn | kit_lobby |
| aviation | high north roof corners | steady red | dusk to dawn | kit_aviation |

By day and in rain: Light from the south-west grazes the pale stone return. The upper glass takes the cool sky, while the lobby makes warm reflections on the avenue pavement.

## 8. Detail level and budget

L2 triangle budget 1800. Pre-build estimate 1622, including the massing and roof allowance.
Take the isolated turntable and the volume comparison first. For the facade pass, take the day,
dusk, night and dead-of-night closeups.

```sh
python3 -I tools/facade_budget.py ribbon:27:7 curtain:13:18 panes:95 shopfront:10 shade:12 canopy:2 --base=300 --budget=1800
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| low wing | flat stone prism | about 55 × 36 m, 33.0 m high | southern and avenue ranges | M_STONE | Broad street wall below the shoulder |
| north range | stone base and glass crown | 36 × 13 m, roof at 52.4 m | north end | M_STONE | Tall horizontal roof edge |
| rear return | stepped stone and glass prism | 26 × 12 m, roof at 50.8 m | west of the atrium | M_STONE | Second, shorter part of the high range |
| roofs | flat skylight, plant prisms and terrace | 13 × 31 m skylight, up to 55.4 m overall | centre, south-west and north deck | M_STONE | Blue strip, pale plant and reddish deck |
| fronts | kit_ribbon, kit_curtain and kit_panes | nine and fourteen levels | avenue, north and south ends and west return | M_PANE and M_STONE | Stone grid and upper glass |
| light elements | kit_lobby and kit_aviation | one door and two high corners | avenue and crown | M_PAVILION and M_LAMP | Ground and roof points after dark |
