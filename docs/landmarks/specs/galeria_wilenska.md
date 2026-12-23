# Dworzec Wileński and the shopping centre

## 1. Identity

The 2002 rail and shopping complex at Targowa 72 wraps its Targowa corner in a rounded white nose of four storeys under a big grey roof slab, joined to a dark blue-green glass wing on round piers along al. Solidarności. A slanted limestone clock tower stands over the station door, with a round glass roof in a pit behind it. The broad pale mall roof runs northeast to the long charcoal arch over the end of the railway platforms. At pavement level, blue folded metro canopies mark the corner and the bus forecourt. The railway passenger door is partway along Solidarności. [ARCHIwum Warszawy project record](https://archiwumlat90.pl/obiekty/obiekt/?id=95) · [Shopping centre owner record](https://www.westfieldgroup.com/portfolio/wilenska) · [Railway entrance](https://www.rynek-kolejowy.pl/wiadomosci/warszawa-wilenska-z-wejsciem-tylko-od-strony-galerii-77848.html)

## 2. Massing

3D check: refs/galeria_wilenska/3dtiles/galeria_wilenska_top.png 2026-12-22

Survey: `python3 -I tools/massing_parts.py 760,-2500,1135,-2195 --heights`. Axes from the OSM outline use (801, −2283) at the prow, with u northeast along (0.8192, −0.5736) parallel to Solidarności and v southeast toward Białostocka. Heights are relative to the Targowa datum. The top view establishes the L-shaped perimeter, the division between the pale decks, and the short side of the mall that carries the platform canopy. The LoD2 bands span terrain and roof levels across the whole outline.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Galeria Wileńska | Named 65-corner, 29,064 m² outline, h 14.2 m. LoD2 bands about 19 m over 17,752 m², 22 m over 2,254 m² and 26 m over 5,566 m² | One connected footprint contains the stepped west ranges, middle mall slab, atrium and narrow station canopy | fixed: replace the OSM shell and the LoD2 runs with the surveyed volumes below |
| Main shopping deck | Broad middle of the named outline, main LoD2 band | Nearly flat light silver-grey roof, roughly square. Three tall public levels plus podium and service depth, about 16–19 m above the road on Solidarności | fixed: set the deck to 15.7 m at the common datum with a low perimeter rim |
| Białostocka loading and parking range | Southeastern edge of the middle block, raised LoD2 band | Narrow raised strip at the roof edge, tall pale wall, recessed two-level parking and loading bays at its foot | fixed: set back the lower wall and lift the strip roof to 18.9 m, with openings under the overhang |
| Białostocka office range | Southwest return of the named outline, high LoD2 band | Roughly 47 × 92 m between the old tenements and the mall. Five tiers at the taller end, including two office tiers about 3.7 m each. Light grey roof, dark grey end and thin dark seam toward the mall | fixed: keep the return and set back the top to 22.6 m |
| Targowa front | West elbow of the named outline, upper LoD2 band | Limestone wall to 12.4 m with a deep doorway and its canopy, a white storey of small windows to 16.7 m, a glass storey set back under its own overhanging slab at 21.6 m, a square court with cream walls, one gabled rooflight on a plinth, white air handlers | fixed 2026-12-22: built in these tiers with the open court |
| White nose | Curved corners in the named outline, highest west LoD2 deck | A round white corner of four storeys to 22.8 m over black shop glass, window ribbons round the bend and five single windows a storey on the straight part, a recessed glass storey, and a grey slab at 25.2 m that comes to a point | fixed 2026-12-22: rebuilt from the view through the reel's camera |
| Glass wing | North side of the west elbow | Five floors of blue-green glass from u 24 to 72, standing 3.4 m out over the pavement on round piers, roof 22.6 m, lower than the nose's slab | fixed 2026-12-22: added, the old model had one dark shell for both |
| Round glass roof and clock tower | West-central elbow in the named outline. LoD2 has a mound on the lower slab and a separate tilted edge | A round glass roof lying low in a pit, a limestone block turned out of the street line with a clock, the station's name and a dark glass slot, its glazed roof sloping from 26.6 to 23.6 m behind a pale rim | fixed 2026-12-22: 26 m rim at 15.9 m, 3.3 m rise, tower on four piers |
| Roof houses and skylights | Small geometry in the LoD2 upper bands | A large service cluster near the southeast of the main deck and several smaller housings. Three large blue-grey rooflights on the high south return, one on the west wing, one near the atrium. Small square skylights punctuate the main deck | fixed: keep the large roofs and plant as massing, with the repeated low hatches scheduled with the roof detail |
| Railway platform canopy | Last 87 × 41 m of the named outline, plus a small LoD2 run near the end | Charcoal low barrel. Its ridgeline runs parallel to the rails. The end face has a pale rail-name beam above an open portal and two pale end piers. Four small rooflights are clustered at the mall end | match across the mapped span. Set the eaves at 13.8 m and the ridge at 16.3 m, with the tracks exposed at the end |
| M2 stair canopies on the forecourt and Solidarności | Entrances 7, 8 and 9 in POIs with `u=1` | Long folded shards of deep blue glass | not ours since 2026-12-22: all of the station's stairs wear the metro entrance form `shard` (props.gd `_metro_shard`, storefronts.gd `WILENSKI_FLIGHTS`) |
| Part at 1093, −2245 | h 24.1 m, LoD2 bands 30–31 m | Tall residential frontage toward Białostocka | not ours: east residential range |
| Part at 808, −2400 | h 24.1 m, LoD2 bands 20–30 m | Long connected green-grey roof across Solidarności | not ours: opposite street block |
| Part at 1079, −2273 | h 20.8 m, LoD2 23–25 m | East corner of the red-roofed or dark-roofed residential block | not ours: east housing |
| Part at 1099, −2300 | h 20.8 m, LoD2 20–24 m | Long wing east of the loading face | not ours: separate building east of the loading lane |
| Part at 856, −2214 | h 20.8 m, LoD2 20–24 m | Red pitched tenements within the west elbow | not ours: Targowa tenements |
| Krajowa Sekcja Kolejarzy at 893, −2481 | h 17.5 m, two low LoD2 bands relative to the part | Separate pale building north of Solidarności | not ours: railway union offices across the road |
| Part at 914, −2450 | h 17.5 m, LoD2 20–22 m | Detached pale northern street building | not ours: across Solidarności |
| Part at 1047, −2213 | h 14.2 m, LoD2 14–18 m | School range south of Białostocka | not ours: school across Białostocka |
| Part at 785, −2493 | h 14.2 m, partial LoD2 at 17–19 m | Separate pitched range at the north edge of the survey | not ours: outside the forecourt |
| Part at 961, −2211 | h 14.2 m, LoD2 about 17 m | Detached southern street range | not ours: beyond Białostocka |
| Part at 1009, −2212 | h 14.0 m tag, 1,156 m² | Broad sports-hall mass across Białostocka | not ours: school grounds |
| Part at 1009, −2241 | h 14.0 m tag, 303 m² | Smaller southern range beside the Białostocka edge | not ours: school grounds |
| Kordegarda at 830, −2196 | h 7.6 m, LoD2 8–12 m | Low separate roof south of the Targowa tenements | not ours: opposite side of the block |
| Railway section office at 1051, −2382 | Named separate office, h 7.6 m, LoD2 about 10 m | Small flat-topped pale block beside the rail shed, with its own court | not ours: keep the PKP PLK Sekcja Eksploatacji outline and LoD2 |
| Part at 1116, −2285 | h 7.6 m, minimal LoD2 cover | Low yard building screened by the east block | not ours: east courtyard |
| Part at 762, −2235 | h 4.5 m tag, 12 m² lift | Small vertical housing at Targowa | not ours: existing metro lift shell |
| Part at 779, −2278 | h 4.5 m tag, 11 m² lift | Small vertical housing on the forecourt | not ours: existing metro lift shell |
| Part at 818, −2314 | h 4.5 m tag, 9 m² lift | Small vertical housing on the Solidarności pavement | not ours: existing metro lift shell |
| Part at 1070, −2386 | h 4.3 m tag, 16 m² | Small yard structure outside the track hall | not ours: railway-office yard |
| Part at 1109, −2272 | h 4.3 m tag, 76 m² | Low roof in east housing yard | not ours: residential outbuilding |
| Part at 1116, −2217 | h 4.3 m, LoD2 about 5 m | Small low roof south of Białostocka | not ours: school side |
| Part at 1120, −2279 | h 4.3 m, LoD2 about 0 m | Low mass among the east yard features | not ours: east courtyard |
| Part at 1129, −2263 | h 4.3 m, LoD2 about 5 m | Detached low roof east of the block | not ours: east courtyard |
| Part at 829, −2211 | h 4.3 m tag, 5 m² | Small service box south of the corner | not ours: separate street service |
| Part at 892, −2239 | h 4.3 m, LoD2 about 4 m | Narrow roof inside the old tenement block | not ours: residential garages |
| Part at 898, −2438 | h 4.3 m, LoD2 about −1 m | Low building on the north pavement side | not ours: across Solidarności |
| Part at 941, −2469 | h 4.3 m, LoD2 about 8 m | Small separate roof north of Solidarności | not ours: across Solidarności |
| Part at 1027, −2255 | h 4.0 m tag, 10 m² | Small structure off the loading frontage | not ours: outside the wing |
| Part at 931, −2499 | h 4.0 m tag, 13 m² | Small service object near the north boundary | not ours: outside the complex |
| Part at 1019, −2239 | h 3.5 m tag, 23 m² | Low yard feature off Białostocka | not ours: school side |
| Part at 1042, −2226 | h 3.5 m tag, minimal LoD2 cover | Low yard feature near the school range | not ours: school side |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| Targowa | SW, the square and ul. Targowa | 315 | refs/wil_street/street/map_1470110194430161.jpg | yes | white nose of four storeys with ribbons round the bend, limestone wall with the mall's name, canopy over the doors |
| Solidarności | NW, al. Solidarności | 225 | refs/wil_sol/street/map_137054561730038.jpg, refs/wil_sol/street/map_1170228206783194.jpg | yes | glass wing over piers, limestone clock tower with the station's name and a dark glass slot, the long mall beyond |
| Białostocka | SE, ul. Białostocka | 45 | none (the street-photo search was not run on this side; unchanged from the first build) | no | blind walls with two rows of window strips, the parking floors |
| track end | NE, the platforms | 135 | none (rail land with no public street) | no | the platform roof on its rows of posts |

Count the large divisions from the street photos and face renders. Negative weights mark solid wall or service gaps. Narrow mullions subdivide the glass fields inside each group.

| Front | `kit_rhythm` weights and floor pattern | Kit |
| --- | --- | --- |
| Targowa | The white nose has three ribbons round the bend and `[1, 1, 1, 1, 1]` single windows on its straight part. The limestone side has the doorway group and four red panels `[3, 1, 1, 1, 1]`, 14 small windows in the white storey and a 12-light ribbon above | `kit_ribbon`, `kit_letters`, `kit_panes`, `kit_shop_band`, `kit_lobby` |
| Solidarności, glass wing and station | Five glass storeys of 24 lights each over the piers. The tower's face reads clock and name, then the dark slot, over nine door lights set back in its shade | `kit_curtain`, `kit_edge_line`, `kit_lobby`, `kit_lesenes` |
| Solidarności, main mall and rail hall | The mall reads as a continuous high blind wall over a low broken shop and ribbon strip `[-1, 2, 2, 2, 2, -1, 3]`. The hall repeats the open structural bays under the deep charcoal band. Keep the steel band and pale piers legible in oblique views | `kit_ribbon`, `kit_shop_band`, `kit_lesenes` |
| Białostocka | The grey return has two horizontal strips. The beige raised parking face has two long groups with a dark stair break. Lower opening groups `[2, 2, 2, 2, 2, -1, 2, 2, 2, 2, 2, 2]`. At the high return, use `[-1, 3, 3, -1]`; the two wide groups sit under the roof | `kit_ribbon`, `kit_lesenes`, `kit_shade` |
| Track end | Broad pale end piers and open centre `[-1, 5, -1]`. A dark sign band crosses the pale portal beam | Massing portal with shared font and emissive lettering |
| Internal loading return | Small paired slots around the loading cut; an economical grid on the sheltered wall | `kit_panes` |

Reference photos include the Solidarności entrance and blue metro stairs ([Mapillary, andpol_2288](https://www.mapillary.com/app/?pKey=140551624757685)), the Białostocka parking galleries ([Mapillary, miguel_andrade](https://www.mapillary.com/app/?pKey=1479596573631188)) and the rail canopy side ([Mapillary, awizonosz](https://www.mapillary.com/app/?pKey=470915167533410)). The Białostocka and track-end faces use their square-on 3D views for long-distance counts. A few office mullions are hidden by the oblique street framing.

## 4. Roof

`refs/galeria_wilenska/3dtiles/galeria_wilenska_top.png` shows the very pale main membrane with a fine grid of square hatches. Keep the raised southern edge as a distinct strip. The taller western decks are cooler grey and carry the square well and five major rectangular glazed roofs. Give the circular dome a low rounded rise and a dark rim. Place the larger plant group toward the southeast of the main roof and a sparse run of smaller volumes toward the centre. The station canopy is a low continuous curved graphite roof, with four hatches grouped near its west end. A simplified seven-by-eight field of dark low hatches follows the main reference roof grid. Five positions leave room for roof equipment. The dome, stair-side tilted roof and large rooflights use the shared quiet glass roof material.

## 5. Colour and material

Use cream limestone and a near-white nose, satin blue-green glass on the wing, and pale aluminium window frames `#edf1ee`. The dark corner glazing offsets the pale metal and stone and stays cool at midday. Roof colour families are light cool-grey membrane `#b8bfc5`, darker office deck `#878b91`, and charcoal steel canopy `#53575e`. The shared building mesh uses `M_STONE` for solids, `M_GLASS_ROOF + 0.75` for the dome and main rooflights, `M_PANE` and `M_PAVILION` for facade glass, and `M_LAMP` for white edge strips and letters.

## 6. Ground

Keep the Targowa plaza clear around the blue metro mouths. The bus side runs along Solidarności, with a wide passenger door at the joint between the glazed corner range and the mall slab. Set the hall roof above the rail tracks and leave the east portal open between the piers. The Białostocka loading recess faces the street under its overhang. The platform and stop surfaces belong to the city map. Station lettering reads `DWORZEC WILEŃSKI` (“Vilnius Station”) above the Solidarności entrance and track portal. The mall sign reads `PRASKI PASAŻ` (“Praga Arcade”) in the game’s own typography. The hypermarket's sign reads `MEGASAM`, the old Praga word for a big self-service shop, in blue; four red panels read MODA, BUTY, KINO and DOM (“fashion, shoes, cinema, home”). The station hall is represented by its external envelope and entry recess.

## 7. Night and hours

Night check: refs/galeria_wilenska/night/galeria_wilenska_night_1.jpg 2026-12-04

Family: screens and shop glass, edge and crown

Profile: retail_podium

The westbound photograph shows cool-white horizontal lines and bright signs against a dark blue-green wall. The schedule below is the game treatment. The mall publishes a 21:00 close on typical shopping days. The photo establishes the lighting hierarchy and colour, with the rail side's hours estimated. [Night photo](https://www.mapillary.com/app/?pKey=204352361530307) · [Published hours](https://www.westfield.com/pl/poland/galeriawilenska/godziny-otwarcia)

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| edges | four long horizontal lines on the Solidarności glass face, returned around the rounded corner | cool white | dusk to late evening | `kit_edge_line` (M_LAMP) |
| letters | the nose, the Targowa doors and the station clock | red mall name, blue hypermarket name, white dial | mall dusk to 23:00, rail through the night | `PixelFont` lettering in `M_LAMP` on the shared mesh |
| lobby | retail vestibule on Targowa and recessed passenger door on Solidarności | warm cream at the mall, neutral white at the station | mall dusk to 21:00, rail at low output overnight | `kit_lobby` with `retail_podium` on the closing lobby |

The shared lamp material keeps the white strips and letters on while city lights are on. The mall vestibule dims with the available `kit_lobby` phase schedule, while the railway entrance uses steady cool pavilion glass. Separate clock cutoffs for edge strips and letters and a dimmer for the rail vestibule need Part B support.

By day and in rain: Late sun warms the limestone above Targowa's doors. The curved dark glass and straight Solidarności field mirror the cooler sky. Wet traffic lanes carry narrow white edge reflections and small sign highlights, with quieter light at the rail door.

## 8. Detail level and budget

L3 triangle budget 7500 (6084 measured 2026-12-23; 2750 before the rebuild for the Wileński still reel). The complex is 319 m long and its west end stands in the middle of the reel's frame, so the nose, the wing, the tower and their letters are built in full; the mall and the rail hall stay at L2.

```sh
python3 -I tools/facade_budget.py curtain:12:18 ribbon:24:14 shopfront:18 shop_band:14:8 shade:25 canopy:3 lesenes:6:10 panes:210 --base=3000 --budget=7500
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| deck | flat prism and raised service strip | about 118 × 134 m, 15.7–18.9 m high | middle and Białostocka edge | M_STONE limestone and pale membrane | Broad low shopping roof and raised parking edge |
| west | rounded prism under a pointed slab, glass wing on piers, tiered block round a court | about 70 × 54 m, roofs at 21.6, 22.6 and 25.2 m | Targowa and Solidarności | M_STONE white, limestone, blue-green | White round nose, dark wing, open court |
| south | setback prism | about 47 × 92 m, 22.6 m roof | Białostocka return | M_STONE pearl-grey | Taller office wing and deep notch at the tenements |
| atrium | round glass roof in a pit and the turned clock tower | 26 m span, tower 25 × 12 m, 26.6 m | behind and over the station door | M_GLASS_ROOF, M_STONE limestone | The clock and the sloping glass |
| plant | rooflights and housings | three large return rooflights, two at west and atrium, one large service yard and small units | named roofs | M_STONE slate and metal | The few rooftop masses visible from the driving camera |
| shed | shallow segmented barrel on fascia and piers | 87 × 41 m, 16.3 m crown | northeast along tracks | M_STONE graphite and pale concrete | Open track portal under the dark curved roof |
| glazing | `kit_curtain`, `kit_ribbon`, `kit_shopfront` | groups in the Facade table | both street fronts and recessed rail door | M_PANE, M_STONE, M_PAVILION | Office ribbons, glass at pavement, station access |
| lights | `kit_edge_line`, `kit_lobby` and letters | four stripes and three sign faces | rounded front and both passenger doors | M_LAMP, M_PAVILION, shared neon | Nighttime identification |
