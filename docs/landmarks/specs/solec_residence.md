# Solec Residence

## 1. Identity

Three linked buildings at Solec 18/20, designed by Apar Projekt. From Solec, two pale limestone fronts frame an open paved court. From Wioślarska, a dark plinth supports a long limestone wing and a charcoal upper block. Planted flat roofs and rectangular plant clusters articulate the top. Solec 20A is the adjoining restored tenement. [Completion and adjoining tenement](https://projektinwestor.pl/aktualnosc/solec-residence-z-pozwoleniem-na-uzytkowanie) · [Facade contractor](https://artrys.pl/realizacje/budynek-mieszkalny-wielorodzinny-7/) · [Wioślarska daylight photo](https://www.matchoffice.pl/najem/meeting-room/warszawa/ul-solec-street-80324)

## 2. Massing

3D check: refs/solec_residence/3dtiles/solec_residence_top.png 2026-12-01

The supplied capture's source manifest records 2026-12-04.

Map survey uses `python3 -I tools/massing_parts.py 925,40,1110,232 --heights`. Local origin at (1005.4, 114.8), u runs southeast beside Wioślarska along (0.611, 0.792), v runs inland. The two street openings in the named plan remain open at grade. Heights are above the site's low ground. Count five pale floor rows above the dark base on the west and north wings, around six on the south wing and three more in the charcoal upper block, at approximately 3.2 m per level.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Named Solec Residence shell at 1024, 164 | 25 corners, 89 × 52 m, 2,474 m², h 20.8 m. No usable LoD2 roof | Three connected buildings and a forecourt cut into the Solec frontage | fixed: separate the plinth, the three principal roof heights and the river-side upper block within the mapped plan |
| Low Wioślarska podium and north garden | Northern tip of named outline | Dark single-storey frontage with a planted lid near the adjoining office. Pale north wing starts about 20 m along the podium | fixed: keep the northern tip at 3.8 m and step the upper wall back past it |
| North Wioślarska wing | Long near-river arm of named outline | Five pale rows over dark base. Flat green terrace with low equipment and an exposed end wall over the podium | fixed: give the limestone wing a 21.2 m deck |
| West wing on Solec | Deep tapered leg of named outline | Five limestone storeys above the dark base, an L-shaped grey plant deck and a planted patch toward the river wing | fixed: set the eave at 20.0 m, with a grey setback deck and green return above |
| Low planted court return | Inside the named shell at the closed end of the court | The top and south orbit show a small green deck against a low dark wall in the notch between the tall wings | fixed: open the upper walls around the return and cap it at about 6.2 m |
| Charcoal river-side tower | Central part of the Wioślarska bar, shares h 20.8 m tag | About three additional rows on the northwest and southwest faces. Flat roof with salmon deck edges and a dark mechanical cap | fixed: dark block to 30.1 m and principal plant to 32.4 m |
| South wing and short link | SE lobe of same outline, stepped back toward Solec | Six upper rows, a slightly higher green flat deck and a narrow neck beside the tower | fixed: use 22.4 m for the south wing and 20.0 m for the link |
| Solec 20A and inner court at 986, 136 | h 17.5 m, 548 m², LoD2 bands 23 and 25 m | Historic pale pink five-storey tenement with a grey roof and an independent open court | not ours: adjoining restored tenement, keep its outline and LoD2 |
| Offices at Ludna/Wioślarska at 983, 118 | h 4.3 m, 554 m², LoD2 bands 26 and 38–40 m. Separate LoD2 return centred at 999.26, 116.68 | Long slab along Ludna and higher white end near the river. A narrow gap and garden podium separate its upper wall from the new housing | not ours: both office runs belong to the block north of the residence |
| Tall slab at 950, 177 | h 57.1 m, 451 m², LoD2 terraces 47–54 m, street block 89173331 | Tall pale housing slab across Solec, small blocks on the roof | not ours: independent slab and existing street block |
| Part at 963, 201 | h 34 m, 429 m², OSM only | Separate long light-coloured flat-roof block across Solec, visible at the bottom of the top view | not ours: opposite frontage |
| Part at 993, 205 | h 10.9 m, 244 m², LoD2 at 11–13 m | Low cream villa with a red hipped roof below the forecourt in the top view | not ours: opposite villa |
| Office at 950, 104 | Named GfK Polonia, h 34 m, LoD2 at 35 and 40 m | Glazed high block across Ludna, visible at the top-left edge | not ours: separate Ludna 2 model in this row |
| The Tides at 1061, 56 | Named 118 × 25 m outline, h 20.8 m, existing whole model | Long orange riverside building across the divided road | not ours: existing `tides` site |
| WTW at 1099, 128 | Named 31 × 18 m outline, h 20.8 m, OSM only | Dark flat-roof club volume to the south of the orange river frontage | not ours: rowing club across the divided road |
| Part at 1063, 206 | h 1.5 m, 9 m², OSM only | Small screened ground-level structure by the south end, partly hidden by trees | not ours: beyond the south wing |

## 3. Facade

The Solec west wing has 11 visible axes across the five upper rows. Use `kit_rhythm` with `[1, 1.6, 1, 1, 1.7, 0.8, 1, 1.7, 1, 0.78, 1.15]`. Stack the wide loggias in bays 2, 5 and 8, with a narrow railing return at the court end. The outer face of the south wing has two stacked balcony groups flanking the cream strip. Use `[1.45, 1, 0.8, 1.45, 1]` there and `[0.85, 0.75, 1.55, -0.45, 1.35]` on its south end.

Along Wioślarska the north wing runs `[1.65, 0.95, 0.9, 1.55, 1.8]`, and the pale wall beneath the tower runs `[1.45, 1.5, 0.9, 0.9, 1.0, -0.7]` toward the narrow blind seam. Its north return has `[1, -1.1, 0.9, 1.0]`. The south wing continues with `[1, 0.9, 1.45, 1.0, 0.8]`. Use deep dark loggia mouths in the wide modules and narrow stone fins between paired casements. Read the darker upper block as six modules along the river `[0.95, 1.05, 1, 1, 1.25, -0.55]` and three on each exposed end `[1, 1, 1.35]`. Use five axes `[1.2, 1, 1, 1, 1.2]` facing the court across its top. Plainer court walls can use even pierced rows.

Use `kit_casement` with `Bars.NONE` for narrow openings and a single mullion in the wider limestone bays. Use `kit_loggia` for the deep balcony mouths, including two stacks on the south end, and `kit_balcony_run` for the two projecting stacks on Solec. Use charcoal screen rails and `kit_shop_band` in the dark base. Make the shed lines above the window groups shallow. Bay widths on the tree-screened Wioślarska frontage are estimates from the square-on and oblique views.

## 4. Roof

The top view shows four upper roof treatments. The west wing has a grey setback L with a dark perimeter and two grouped banks of pale-grey ducts. The north wing has an olive terrace and a long dark plant group. The south wing has an olive perimeter with a roughly square grey field of clustered plant in the middle. The charcoal tower has muted salmon paving on its river and south edges, an olive inner margin and two principal dark rectangular plant volumes. Keep both the low green roof over the northern plinth and the smaller planted court return visible from above. Use low light limestone edges and flat levels.

## 5. Colour and material

Limestone walls are `#d4cbbb`, the charcoal accent is `#3f4449` and the dark bronze frames are `#282a30`. Use `#34383c` for the street plinth, `#777a7c` for grey membrane roofs, `#737148` for planted areas and `#a87054` for the upper paved terrace. Use M_STONE for structure, M_PANE for upper glazing and M_PAVILION for the illuminated base glass.

## 6. Ground

Leave the court opening and the curb line on Solec clear. The Wioślarska base is a continuous low dark band with recessed shop glazing and a narrow lip above. Use wall collision around the mapped perimeter. Set “Fasolka” in soft white on the north Wioślarska fascia.

## 7. Night and hours

Night check: refs/solec_residence/night/solec_residence_night_1.jpg 2026-08-26

Family: residential grid, screens and shop glass

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| edges | strip over Wioślarska shop fascia near the north end | warm amber | blue hour to shop close | kit_edge_line |
| lobby | recessed residential doors on Solec | warm cream | dusk to dawn | kit_lobby |
| lobby | Wioślarska storefront glazing beneath the strip | warm neutral | dusk to shop close | kit_lobby with closes |
| letters | one Wioślarska shop fascia, “Fasolka” | soft white | dusk to shop close | emissive mesh lettering |

The storefront glass uses the closing lobby schedule. The current edge and letter materials keep glowing while the city lights are on. The separate shop-close timing for those two elements needs an hours-aware lamp material.

By day and in rain: Late sun warms the limestone on Solec, while the blue sky reads in the river-side glass. On wet paving the shop glass casts a broad reflection below a sharper warm fascia strip.

## 8. Detail level and budget

L2 triangle budget 2850. The pre-build estimate is 2632 triangles. The build uses fewer projecting balconies and single mullions in selected wide bays. Use the top and orbit turntable at massing review and the day, dusk, night and dead-of-night closeups after the facade build.

```sh
python3 -I tools/facade_budget.py casement:176 panes:70 loggia:34 balcony_run:18 shade:32 shop_band:6:9 stair_strip:3:6 --base=510 --budget=2850
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| podium | stepped perimeter prism | 3.8 m high | named plan and northern tip | M_STONE charcoal | Long street plinth and low garden |
| north | flat roof wing | 21.2 m deck, about 24 × 14 m exposed terrace | northwest along Wioślarska | M_STONE limestone and olive | Green roof over five pale storeys |
| west | bent prism with low setback atop its roof | 20.0 m eave | Solec side, northwest of forecourt | M_STONE limestone and membrane | Grey L and roof garden return |
| court_return | low prism with planted flat lid | approximately 9 × 9 m, deck at 6.2 m | closed end of the Solec forecourt | M_STONE charcoal and olive | Low step at the back of the court |
| tower | tall rectangular upper mass | about 24 × 13 m, 30.1 m lid | Wioślarska at the middle of the plan | M_STONE charcoal and salmon | Three dark upper rows and flat terrace |
| south | flat-roof wing and neck | 22.4 m deck, about 23 × 23 m | southeast of forecourt | M_STONE limestone and olive | Setback green roof tower at the end |
| plant | groups of low boxes | main groups 1–2.3 m high | all four upper decks | M_STONE muted grey | Roof equipment silhouettes |
| bays | casements, loggias and rails | five to six rows plus tower | both street fronts and returns | M_PANE and M_STONE | Wide and narrow limestone modules |
| retail | glass, edge light and fascia | one storey | Wioślarska plinth | M_PAVILION and M_LAMP | Warm street shop frontage |
