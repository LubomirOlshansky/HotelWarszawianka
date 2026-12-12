# Pałac Błękitny (Sky Blue Palace, Senatorska 35/37)

## 1. Identity

Classicist palace complex of the Zamoyski family (rebuilt by Fryderyk Albert Lessel in the 1810s–1820s and restored 1948–1950 by Zasław Malicki and Bruno Zborowski) standing between ul. Senatorska, ul. Marszałkowska and Ogród Saski (Ogród Błękitny). Five unmistakable features make a passer-by name it:

1. **Weathered blue-green patina copper hipped roofs** spanning all five connected palace volumes (the palace's namesake), punctuated by slender pale chimney stacks and no dormers.
2. **Deep U-shaped courtyard of honour** opening north-west toward ul. Senatorska behind a low stone plinth and wrought-iron fence, centred on a large **octagonal stone basin** with clipped perimeter planting beds.
3. **Two-storey main corpus** closing the south-east side of the courtyard with a projecting **four-column Tuscan ground-floor portico**, first-floor balcony terrace, pilastered three-bay breakfront and central triangular pediment cutting into the hipped copper roof.
4. **Flanking outbuildings with corner balconies**: the east outbuilding turns the ul. Senatorska corner with a **chamfered three-bay front and wrought-iron balcony**, mirrored on the west outbuilding's north-west Plac Bankowy end by a rusticated front with a **triple French window and wrought-iron balcony**.
5. **Monumental SW Library pavilion** (former Biblioteka Ordynacji Zamoyskich) projecting directly beside the Marszałkowska tram tracks: taller than the outbuilding, with a rusticated ground floor, corner quoins, and tall **round-arched upper windows crowned by triangular pediments**.

## 2. Massing

3D check: refs/palac_blekitny/3dtiles/blekitny_palac_top.png 2026-12-10, with the eight orbit views `blekitny_palac_h000.png` through `blekitny_palac_h315.png`.

Survey: `python3 -I tools/massing_parts.py --heights -1390,-970,-1230,-810` plus `landmarks[128]` (`Pałac Błękitny`, 43 vertices, `x = [-1361.4, -1264.7]`, `z = [-969.8, -862.2]`) in `game/map/centrum.json`. GUGiK LoD2 (`game/map/lod2.bin`) has zero cells over the palace itself; only the neighbouring 3-storey office building to the north-east (`buildings[4577]`) has LoD2 roof cells (~13.0–14.0 m above ground). All five palace volumes align on a single rotated orthogonal axis: local `u` along the main corpus courtyard front (bearing 37.5° NE, unit `(0.6089, -0.7932)`), local `v` pointing NW into the courtyard (bearing 307.5° NW, unit `(-0.7932, -0.6089)`), origin at the SW inner courtyard corner `(-1313.80, -903.60)`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Main corpus (`landmarks[128]` SE core, `u = -2.6..38.0`, `v = -15.6..0.0`) | named 43-corner landmark outline, no OSM height tag, no LoD2 | 2 tall classicist storeys (~4.6 m + ~5.0 m + cornice = 10.3 m eave), hipped patina-copper roof rising to 14.1 m ridge (matching the NE neighbour's ~14 m ridge), 4-column NW portico + central roof pediment | fixed: built as its own 40.6 × 14.8 m shell, eave 10.3 m, ridge 14.1 m, with projecting NW portico and SE risalit |
| West outbuilding + SW link (`landmarks[128]` SW wing, `u = -15.0..0.0`, `v = 0.0..48.9`, link `u = -19.4..-2.6`, `v = -6.5..3.6`) | part of `landmarks[128]`, no OSM height tag, no LoD2 | 2 lower storeys (eave 8.8 m, ~1.5 m below main corpus), hipped copper roof to 12.3 m ridge turning 90° SW along the connecting link to the Library; 0.7 m forward step on NW courtyard-side half | fixed: built as 15.0 × 48.9 m shell + 16.8 × 10.1 m link, eave 8.8 m, ridge 12.3 m |
| East outbuilding + SE cross-pavilion (`landmarks[128]` NE wing, `u = 36.4..52.5`, `v = -0.7..48.8`) | part of `landmarks[128]`, no OSM height tag, no LoD2 | 2 lower storeys (eave 8.8 m, ridge 12.3 m), chamfered NW corner facing Senatorska (`v30..v31`, 9.3 m), and a 2.2 m projecting SE pavilion on Senatorska (`v = -0.7..13.4`) under a transverse hip | fixed: built to exact 10-corner chamfered footprint with main hip and transverse SE cross-hip, eave 8.8 m, ridge 12.3 m |
| NE return wing (`landmarks[128]` NE tail, `u = 37.6..60.4`, `v = -15.6..-7.1`) | part of `landmarks[128]`, no OSM height tag, no LoD2 | 2 lower storeys (eave 8.8 m, hipped copper ridge 11.8 m) extending NE behind the east outbuilding toward the garden, stopping cleanly SW of the grey-roofed neighbour | fixed: built as 22.8 × 8.5 m hipped wing, eave 8.8 m, ridge 11.8 m |
| SW Library pavilion (`buildings[10525]` at `-1334, -880`, inside `landmarks[128]`, `u = -46.1..-19.4`, `v = -8.2..+8.0`) | h 14.0 m (OSM tag only), 13 corners, 27 × 16 m, 431 m², no LoD2 | 2 tall monumental storeys (~4.0 m rusticated base + ~6.2 m hall + entablature = 11.0 m eave), hipped copper roof to 14.8 m ridge (taller than outbuilding), shallow NW central risalit (4.1 × 0.8 m) | match (height ~14.8 m ridge close to OSM 14.0 m; built whole as part of `palac_blekitny`, suppressing `buildings[10525]`) |
| NE grey-roofed neighbour (`buildings[4577]` at `-1269, -961`, `u = 60.8..84.2`, `v = -8.5..4.2`) | h 10.9 m (LoD2 roof band 13 m), 12 corners, 23 × 11 m, 244 m² | 3-storey cream office block with hipped grey zinc roof and dormers (`vbnBWDYLwBq8191uDYALLw_h168.jpg`), separate plot NE of the palace | not ours: outside `landmarks[128]`; kept untouched by the city |
| Small utility kiosk at `-1376, -968` | h 4.3 m (OSM tag only), 4 × 4 m, 17 m² | Small structure across ul. Senatorska NW of the site | not ours: across Senatorska, outside the palace block |

## 3. Facade, base to top

**Sides table**

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| north-west | ul. Senatorska / Plac Bankowy (courtyard opening & both outbuilding ends) | 225 | refs/palac_blekitny/streetview/R6wFQCvEAUXFJGuw3LHGQQ_h117.jpg, refs/palac_blekitny/streetview/R6wFQCvEAUXFJGuw3LHGQQ_h077.jpg, refs/palac_blekitny/streetview/R6wFQCvEAUXFJGuw3LHGQQ_h157.jpg | yes | Open courtyard behind low stone wall, piers and iron railings; west outbuilding NW end (2 storeys, rusticated bands, ground small windows, upper triple French window with wrought-iron balcony); east outbuilding chamfered NW corner (2 storeys, central upper iron balcony); recessed 2-storey 11-bay main corpus with 4-column Tuscan portico and pediment |
| north-east | ul. Senatorska (east outbuilding & cross-hip pavilion) | 180 | refs/palac_blekitny/streetview/vbnBWDYLwBq8191uDYALLw_h208.jpg, refs/palac_blekitny/streetview/vbnBWDYLwBq8191uDYALLw_h248.jpg | yes | 2-storey pale plaster wing behind low plinth and iron fence; chamfered NW corner with 3 bays and upper iron balcony; 8 regular casement bays along the 28.4 m main run plus 3 bays on the projecting 13.2 m SE cross-hip pavilion; dark wooden cross-bar windows, pale cornice, green-blue hipped roof with chimney stacks |
| south-west | ul. Marszałkowska tramway (west outbuilding & SW Library pavilion) | 315 | refs/palac_blekitny/streetview/JzaRuJUP_0o3rcd0f7GPDg_h056.jpg, refs/palac_blekitny/street/map_482850687865993.jpg, refs/palac_blekitny/street/map_531215742767484.jpg, refs/palac_blekitny/street/map_1053123852996283.jpg | yes | West outbuilding 44.8 m side: 2 storeys, rusticated ground floor, stringcourse, 13 regular rectangular casement bays with dark wood frames (`Bars.CROSS`), dentil cornice; Library pavilion projecting SW: taller 2 storeys, rusticated base, corner quoins, 3 tall round-arched upper bays under triangular pediments on the 16 m SW tram front and 5 arched pedimented bays on the 26.7 m NW return |
| south-east | Ogród Błękitny / Park Saski (garden elevation of main corpus, Library & NE return) | 45 | none (park garden screened by dense trees; no street views this side; elevation read from 3D Tiles `blekitny_palac_h315.png`) | no | 2-storey pale plaster garden front of the main corpus (11 bays, shallow 3-bay central breakfront), 5-bay arched Library SE return, and 6-bay 2-storey NE return wing under continuous green-blue copper hipped roofs |

**Bay rhythms and articulation**

- **Base**: continuous dark warm-granite plinth (`0.55 m` above grade) around every wing; horizontal rustication bands (`kit_bands`) on the Library pavilion ground floor (all street-visible faces), the West Outbuilding NW and SW fronts, and the Main Corpus ground floor flanking the portico; continuous projecting stringcourse ledge (`kit_ledge`) separating ground and first floors (`+4.1 m` on outbuildings/Library, `+4.6 m` on main corpus) with `kit_shade` beneath.
- **Main Corpus courtyard NW front** (`35.8 m`, 2 storeys): `kit_rhythm` `[-0.3, 1, 1, 1, 1, -0.25, 1.15, 1.15, 1.15, -0.25, 1, 1, 1, 1, -0.3]` (4 + 3 + 4 = **11 bays**). Ground floor: 8 dressed casements (`Bars.CROSS`, `PAL_OAK` frame, `PAL_WHITE_STONE` trim) flanking the central 3-bay projecting **4-column Tuscan portico** (`v = 0..3.2 m`, steps, 4 columns, entablature, iron/stone balustrade terrace at `+4.6 m`, 3 arched/rectangular entrance doors behind with warm `kit_lobby` glass). Upper floor: 11 tall dressed casements, the central 3 bays framed by 4 `kit_lesenes` piers and crowned by a shallow projecting `kit_pediment` at the cornice.
- **Main Corpus garden SE front** (`40.6 m`, 2 storeys): `kit_rhythm` `[-0.3, 1, 1, 1, 1, -0.25, 1.15, 1.15, 1.15, -0.25, 1, 1, 1, 1, -0.3]` (**11 bays**), dressed `kit_casements` (`Bars.MULLION`, `PAL_OAK` frame).
- **West Outbuilding**:
  - SW Marszałkowska hero front (`44.8 m`): `kit_rhythm` `[-0.4, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -0.4]` (**13 bays**), 2 storeys of `kit_casements` (`Bars.CROSS`, `PAL_OAK` frame, `PAL_WHITE_STONE` trim).
  - NW Plac Bankowy hero end (`15.1 m`, two planes stepping forward 0.7 m on the `9.1 m` courtyard half): on the `9.1 m` front, `kit_rhythm` `[-0.35, 0.85, 1.0, 0.85, -0.35]` (triple upper French window behind a projecting wrought-iron balcony `kit_balcony_run Rail.SCREEN`, rusticated ground floor with 2 rectangular windows); on the `5.8 m` recessed Marszałkowska half, `[-0.3, 1, -0.3]` (1 bay, 2 storeys).
  - NE courtyard front (`48.9 m`): `kit_rhythm` `[-0.35, 1, 1, 1, 1, 1, 1, 1.2, 1, 1, 1, 1, 1, 1, -0.35]` (**13 bays**, central ground bay arched `kit_gateway` + warm `kit_lobby` theatre/courtyard door; remaining openings `kit_casements` `Bars.MULLION`).
- **East Outbuilding**:
  - NE Senatorska hero front: `28.4 m` main run `[-0.35, 1, 1, 1, 1, 1, 1, 1, 1, -0.35]` (**8 bays**), plus `13.2 m` projecting SE pavilion `[-0.35, 1, 1, 1, -0.35]` (**3 bays**), 2 storeys of `kit_casements` (`Bars.CROSS`, `PAL_OAK` frame, `PAL_WHITE_STONE` trim), with a ground-floor restaurant entrance (`kit_door` + `kit_lobby`) in bay 2 of the main run.
  - Chamfered NW Senatorska corner (`9.3 m`): `kit_rhythm` `[-0.3, 1, 1.2, 1, -0.3]` (**3 bays**), 2 storeys with projecting wrought-iron balcony (`kit_balcony_run Rail.SCREEN`) across the central upper bay.
  - NW courtyard end (`8.4 m`): `kit_rhythm` `[-0.3, 1, 1, -0.3]` (**2 bays**), 2 storeys.
  - SW courtyard front (`48.7 m`): `kit_rhythm` `[-0.35, 1, 1, 1, 1, 1, 1, 1.2, 1, 1, 1, 1, 1, 1, -0.35]` (**13 bays**, central ground bay arched `kit_gateway` + `kit_lobby`; remaining openings `kit_casements` `Bars.MULLION`).
- **SW Library Pavilion**:
  - SW Marszałkowska hero front (`16.0 m`): `kit_rhythm` `[-0.45, 1, 1, 1, -0.45]` (**3 monumental bays**), rusticated ground floor (`kit_bands` + 3 small rectangular `kit_casements`), corner quoins (`kit_pilaster` strips), upper floor 3 tall round-arched windows (`kit_tenement_window Head.ARCH`) each crowned by a triangular stone pediment (`kit_pediment`).
  - NW Marszałkowska/court-approach hero front (`26.7 m`): `kit_rhythm` `[-0.4, 1, 1, -0.2, 1.25, -0.2, 1, 1, -0.4]` (**5 monumental bays**, centre bay on the 0.8 m risalit), rusticated ground floor with 5 rectangular casements, upper floor 5 tall `kit_tenement_window Head.ARCH` + triangular `kit_pediment` hoods.
  - SE garden front (`26.5 m`): `kit_rhythm` `[-0.4, 1, 1, 1, 1, 1, -0.4]` (**5 bays**), 5 upper `kit_tenement_window Head.ARCH` + 5 ground `kit_casements`.
- **NE Return Wing**: NW yard face (`12.9 m`, 3 bays `[-0.3, 1, 1, 1, -0.3]` `kit_casements` `Bars.MULLION`); SE garden face (`22.8 m`, 6 bays `kit_panes`); NE end blank party/garden wall.
- **Top**: projecting white-stone classical entablature cornice (`kit_cornice`, `PAL_WHITE_STONE`) and `kit_shade` band under the eaves of every wing.

## 4. Roof

Counted from `refs/palac_blekitny/3dtiles/blekitny_palac_top.png` and verified on `blekitny_palac_h045.png`, `h090.png`, `h135.png`, `h180.png`, `h225.png`, `h315.png`:

- **Shape**: five continuous, cleanly mitered **hipped roofs** with 0.35 m eaves overhang in weathered blue-green patina copper:
  1. Main Corpus: hipped roof from `10.3 m` eave to `14.1 m` ridge along `u = 4.5..31.5`, `v = -7.2`, broken on the NW courtyard slope by the central triangular pediment gable.
  2. West Outbuilding + SW Link: hipped roof from `8.8 m` eave to `12.3 m` ridge along `u = -7.5`, `v = -1.5..41.5`, with a cross-ridge hip along the SW link (`v = -1.5`, `u = -19.4..-7.5`) tucking cleanly against the Library hip.
  3. East Outbuilding: hipped roof from `8.8 m` eave to `12.3 m` ridge along `u = 43.8`, `v = 0.0..41.5` (hipped across the chamfered NW corner), plus a transverse cross-hip over the projecting SE pavilion (`v = 6.0`, `u = 43.8..47.5`).
  4. NE Return Wing: hipped roof from `8.8 m` eave to `11.8 m` ridge along `v = -11.4`, `u = 43.8..56.5`.
  5. SW Library Pavilion: taller hipped roof from `11.0 m` eave to `14.8 m` ridge along `v = -0.1`, `u = -38.5..-27.0`.
- **Dormers**: **none** (0 dormers on any of the copper roofs).
- **Chimneys**: **14 pale stone chimney stacks** (`kit_chimney`, `PAL_CREAM_STONE`) counted directly from the top view: 3 on the Main Corpus, 4 on the West Outbuilding ridge, 4 on the East Outbuilding ridge + 1 at the SE cross-hip junction, and 2 on the Library Pavilion ridge.

## 5. Colour and material

Three colours clearly separated (sampled from daylight Street View `R6wFQCvEAUXFJGuw3LHGQQ_h117.jpg`, `JzaRuJUP_0o3rcd0f7GPDg_h056.jpg`, `vbnBWDYLwBq8191uDYALLw_h208.jpg` and Mapillary `map_1053123852996283.jpg`, `map_482850687865993.jpg`, mapped to `facade_kit.gd` palette):

- **Wall**: warm pale cream-ochre plaster `PAL_CREAM_STONE` (`#e2d8c4`, with slightly warmer rusticated ground floor `PAL_SANDSTONE` lightened `#d7c4a5`), crisp off-white stone cornices, stringcourses, portico columns and window surrounds (`PAL_WHITE_STONE.lightened(0.04)`, `#f2f0e8`) and plinth in `PAL_WARM_GRANITE.darkened(0.12)`.
- **Accent**: bright weathered blue-green patina copper roofs (`PAL_PATINA_COPPER.lightened(0.16)`, `#88b0a1`, the defining accent of the whole block) and wrought-iron balconies/fence railings in `PAL_IRON` (`#2a2c2f`).
- **Window frames**: dark oak wood `PAL_OAK` (`#5e432f`) over dark glazing `PAL_GLASS_DARK` (`#323a40`, `M_PANE`).
- **Courtyard & basin**: pale flagstone paving `PAL_PALE_CONCRETE` (`#d4d0c6`), stone basin coping `PAL_WHITE_STONE`, calm slate-teal water surface `Color("#3a4c50")` (`M_STONE`).
- All solid architecture uses `M_STONE`, ordinary windows `M_PANE`, and warm ground-floor entrance doors `M_PAVILION` (`kit_lobby`, `closes = true`). No new materials, lights or MultiMeshes.

## 6. Ground

- **Courtyard of honour** (`u = 0.0..36.4`, `v = 0.0..48.8`): flat pale stone paved forecourt (`+0.12 m` above grade) centred on the **octagonal stone basin** (`u = 12.0..24.4`, `v = 20.5..35.5`, 12.4 × 15.0 m chamfered rectangle): outer pale stone kerb (`0.45 m` high), low dark-earth planting apron at the four chamfered corners, inner stone rim (`0.60 m` high), and recessed dark water surface (`+0.42 m`).
- **NW Senatorska perimeter wall & entrance gate** (`v = 48.8`, `u = 0.0..36.8`): low pale-stone plinth wall (`0.75 m` high) with six square classical stone gate piers (`2.8 m` high with caps), open central carriage driveway (`u = 15.0..21.8`), and dark iron fence top/bottom rails across the side spans.
- **Park trees**: untouched (owned by the city tree layer). No venue signage added (no commercial neon exists on the facades; the temporary white cloth fence banner is omitted).

## 7. Night and hours

Night check: refs/palac_blekitny/street/map_1885464489113186.jpg 2026-11-28 (16:50 winter dusk/night dashcam frame showing the SW Library pavilion completely un-floodlit with a dark upper storey and one dimly warm-lit window; the Senatorska and courtyard elevations are unread in the dark dashcam sequence and escalated for a dedicated night photo; web search confirms the palace has no permanent exterior floodlighting).
Family: floodlit stone
Profile: public_dark (abandoned/dim historic palace: dark upper storey all night, sparse warm ground-floor windows in the evening, off by dead of night; no exterior stone floodlight)

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | Main corpus portico entrance doors, west & east courtyard arched doorways, and Senatorska restaurant entrance | warm amber (`#f0c47a`) | dusk to 23:00 (closing) | `kit_lobby(..., closes = true)` |

By day and in rain: the SW Marszałkowska Library and West Outbuilding fronts go warm gold at late afternoon golden hour while the blue-green patina copper hipped roofs catch the low sun against the park trees; at night in rain the wet asphalt of Marszałkowska and Senatorska reflects street lamps and the subtle warm glow of the ground-floor entrance panes while the un-floodlit upper palace stays dark and atmospheric.

## 8. Detail level and budget

L3, triangle budget 5600.

Pre-build count via `python3 -I tools/facade_budget.py`:

```sh
python3 -I tools/facade_budget.py casement_dressed:140 casement:50 tenement_window:13 balcony_run:3 gateway:4 lesenes:4:4 shade:20 chimney:14 panes:24 --base=1650 --budget=5600
```
Estimated total: 4,286 triangles (under budget 5,600, leaving ~1,300 triangles headroom for exact cornice/ledge/portico/basin geometry without ever raising the budget).

Shots to take:
- Turntable (`tools/turntable.sh palac_blekitny`): all 8 sides lit/flat/silhouette/night + top view.
- Facade closeups (`tools/closeups.sh palac_blekitny --rain`): four sides at driving zoom across day, dusk, night, dead of night and wet night.
- Compare sheets (`tools/refs_compare.py palac_blekitny` and `--sides`, kept strictly local in `refs/palac_blekitny/`).

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| main_corpus | rectangular shell with shallow SE breakfront (`_wall`, `kit_ledge`, `kit_cornice`, `kit_bands`) | 40.6 × 14.8 m, eave 10.3 m | `u = -2.6..38.0`, `v = -15.6..0.0` | `M_STONE` `PAL_SANDSTONE` wall, `PAL_WHITE_STONE` trim | 2-storey palace core |
| main_portico | 4-column Tuscan portico (`kit_colonnade`, `kit_balcony_run SOLID`, `kit_pediment`, `kit_door`, `kit_lobby`) | 11.4 × 3.2 m podium + balcony at 4.6 m, pediment at 10.3 m | main corpus NW centre `u = 12.2..23.6`, `v = 0.0..3.2` | `M_STONE` `PAL_WHITE_STONE`, `M_PAVILION` warm glass | 4-column courtyard portico & pediment |
| main_windows | 11-bay NW & SE elevations (`kit_casements` `Bars.CROSS` / `Bars.MULLION`, `kit_lesenes`) | 2 storeys × 11 bays each face | main corpus NW & SE faces | `M_STONE` `PAL_OAK` frames, `M_PANE` `PAL_GLASS_DARK` | 11-bay classicist courtyard & garden fronts |
| west_wing | shell + SW link (`_wall`, `kit_ledge`, `kit_cornice`, `kit_bands`, `kit_casements`, `kit_balcony_run SCREEN`, `kit_gateway`, `kit_lobby`) | 15.0 × 48.9 m + 16.8 × 10.1 m link, eave 8.8 m | `u = -15.0..0.0`, `v = 0.0..48.9` | `M_STONE` `PAL_SANDSTONE`, `PAL_OAK`, `PAL_IRON`, `M_PANE` | Marszałkowska 13-bay front & NW iron balcony |
| east_wing | chamfered shell + SE cross-pavilion (`_wall`, `kit_ledge`, `kit_cornice`, `kit_casements`, `kit_balcony_run SCREEN`, `kit_gateway`, `kit_door`, `kit_lobby`) | 15.0 × 48.8 m + 13.2 × 2.2 m pavilion, eave 8.8 m | `u = 36.4..52.5`, `v = -0.7..48.8` | `M_STONE` `PAL_SANDSTONE`, `PAL_OAK`, `PAL_IRON`, `M_PANE` | Senatorska 8+3 bay front & chamfered NW balcony |
| ne_return | hipped rear return wing (`_wall`, `kit_cornice`, `kit_casements`, `kit_panes`) | 22.8 × 8.5 m, eave 8.8 m | `u = 37.6..60.4`, `v = -15.6..-7.1` | `M_STONE` `PAL_SANDSTONE`, `M_PANE` | NE garden return stopping before neighbour |
| library_pavilion | monumental 2-storey shell with NW risalit (`_wall`, `kit_bands`, `kit_pilaster`, `kit_cornice`, `kit_tenement_window ARCH`, `kit_pediment`, `kit_casements`) | 26.8 × 16.0 m, eave 11.0 m | `u = -46.1..-19.4`, `v = -8.2..+8.0` | `M_STONE` `PAL_SANDSTONE`, `PAL_WHITE_STONE`, `PAL_OAK`, `M_PANE` | SW Library arched pedimented windows & quoins |
| copper_roofs | five mitered hipped roofs (`_frustum` / custom hipped slopes) + 14 `kit_chimney` | main 14.1 m, wings 12.3 m, return 11.8 m, library 14.8 m | over all five volumes, 0.35 m eaves | `M_STONE` `PAL_PATINA_COPPER`, `PAL_CREAM_STONE` stacks | namesake blue-green copper hipped roofs & chimneys |
| courtyard_basin | paved court, octagonal stone basin & NW stone/iron gate fence (`_cap`, `_prism`, `_lbox`) | court 36.4 × 48.8 m; basin 12.4 × 15.0 m; fence 36.8 m | `u = 0.0..36.4`, `v = 0.0..48.8` | `M_STONE` `PAL_PALE_CONCRETE`, `PAL_WHITE_STONE`, `PAL_IRON` | courtyard of honour, octagonal basin & Senatorska fence |
