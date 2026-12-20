# Kino Muranów (ul. Generała Andersa 3–7)

Site key `kino_muranow` in `game/scripts/landmarks/muranow.gd` (`_find_kino_muranow`, `_build_kino_muranow`).
Full rebuild (2026-12-18) of Bohdan Lachert's 1950s socialist-realist complex on ul. Generała Andersa 3–7, replacing the v2 pilot: both four-storey residential blocks (OSM 2014 and 2904), the monumental recessed central gate arch block with its open barrel-vaulted passage, the full stepped arcaded podium (OSM 2018) with both grand exterior staircases and balustraded terrace, both two-storey cream corner pavilions (South: Stołeczne Centrum Osób Niepełnosprawnych OSM 7281; North: OSM 10102), the two fluted terrace columns with dark ball finials, the cinema front (red `MURANÓW`, white `KINO`, doors, poster boards, café garden, festoons and paper lanterns), and the round putti fountain on Skwer Batalionu "Wigry". Quest stop of "Kino objazdowe" (`docs/design/kino-tour.md`).

Sources (gitignored, never shipped): `refs/kino_muranow/3dtiles/` (8 orbit views `h000`–`h315` + `top`), `refs/kino_muranow/photos/commons_01.jpg`–`commons_19.jpg` (2025 high-res Commons facades), `refs/kino_muranow/streetview/` (Andersa, al. Solidarności, courtyard west face, cinema forecourt), `refs/kino_muranow/street/` (Mapillary square, paths, dusk captures). Side-by-side photo inventory in `build/km/inventory.md`.

## 1. Identity

1. The long 170 m socialist-realist ensemble rising in two tiers above Skwer Batalionu "Wigry": a cream stepped arcaded podium (9 round arches on each wing) with a balustraded terrace and two wide exterior staircases flanking the projecting cinema entrance.
2. The bold red `MURANÓW` and flanking white `KINO` signs over the glazed cinema doors and lit poster boards, with the café garden, warm bulb festoons and paper lanterns in front.
3. The monumental recessed central gate arch block between the two four-storey taupe-beige residential blocks: a giant three-storey open barrel-vaulted round arch framed by a broad pale entablature, raised attic parapet, and two tall fluted cream terrace columns with dark ball finials.
4. Two symmetrical two-storey cream corner pavilions anchoring the al. Solidarności (south) and ul. Nowolipie (north) ends of the podium.
5. The round green-bronze putti fountain up three granite steps in front of the cinema on Skwer Batalionu "Wigry".

## 2. Massing

Frame: `KM_O = (-1653.5, -1212.1)` (cinema entrance middle), `KM_U = (0.481, 0.876)` (SSE along the front), `KM_V = (0.876, -0.481)` (ENE out to the square). Square ground `g ≈ 9.0–9.5 m`; podium terrace deck `top = g + 5.1 m` (`y ≈ 14.6 m`, matching the courtyard terrain at `14.4–15.2 m`).

3D check: refs/kino_muranow/3dtiles/kino_muranow_top.png 2026-12-18, with all eight orbit views (`h000`–`h315`) and GUGiK LoD2 roof levels (`tools/massing_parts.py --at=-1661.5,-1209.8 --radius=110 --heights`).

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| podium & cinema (`idx=2018`) | h 4.3 m (OSM tag only), 48 corners, 168 × 45 m, 2501 m2 (`u = -85.8..82.0`, `v = -43.7..0.0`); LoD2 18 m over arch | stepped 1-storey cream podium (~5.1 m above square) with 9-bay north & south arcaded wings, diagonal step-outs, two grand exterior staircases, central projecting cinema front, and north/south 1-storey links | fixed: built to exact stepped OSM outline at `g + 5.1 m`, recessed behind 3D open arcades, with both grand staircases and balustraded terrace |
| north residential block (`idx=2014`) | h 14.2 m (LoD2 roof `y = 28.4 m`), 16 corners, 78 × 12 m, 794 m2 (`u = -78.1..-0.6`, `v = -38.9..-26.1`) | 4 storeys above terrace (~14.5 m over terrace to parapet, flat grey roof at `y ≈ 28.4 m` with 3 chimney clusters), blind north gable, courtyard central & end risalits | fixed: raised to full LoD2 elevation (`top + 14.5 m` parapet), flat roof with 3 chimney clusters, accurate courtyard risalits |
| south residential block (`idx=2904`) | h 14.2 m (LoD2 roof `y = 28.4 m`), 14 corners, 76 × 12 m, 763 m2 (`u = -0.8..75.0`, `v = -39.2..-27.4`) | 4 storeys above terrace (~14.5 m over terrace to parapet, flat grey roof at `y ≈ 28.4 m` with 3 chimney clusters), butts against neighbour al. Solidarności 72 at south end, courtyard risalits | fixed: raised to full LoD2 elevation (`top + 14.5 m` parapet), flat roof with 3 chimney clusters, accurate courtyard risalits |
| central gate arch block (bridge of `2014`/`2904`/`2018`) | bridge between `u = -5.7` and `u = 4.4`, `v = -36.5..-30.7`, LoD2 roof 18 m over square | recessed ~3.5 m behind blocks' east front (`v = -30.7`), giant 3-storey open round arch (~5.0 m wide, springing ~7.2 m), raised east attic parapet ~1.5 m above blocks' cornice, flanked by narrow recessed balcony slots | fixed: recessed to real `v = -30.7`, real open barrel vault (`kit_open_portal`), no east windows, raised attic + flanking recessed balcony slots |
| south corner pavilion (`idx=7281`, Stołeczne Centrum Osób Niepełnosprawnych) | h 7.6 m (LoD2 roof `y = 18.1–18.3 m`), 8 corners, 15 × 8 m, 116 m2 (`u = 68.8..83.3`, `v = -20.9..-12.8`) | 2-storey cream neoclassical corner pavilion (~9.2 m above street, ~3.8 m above terrace), flat roof behind low parapet | fixed: added to site zone and modelled as 2-storey cream pavilion (`y = 18.3 m`) |
| north corner pavilion (`idx=10102`) | h 7.6 m (LoD2 roof `y = 18.1–18.3 m`), 7 corners, 15 × 8 m, 117 m2 (`u = -84.2..-69.4`, `v = -18.9..-10.8`) | matching 2-storey cream neoclassical corner pavilion (~9.2 m above street, ~3.8 m above terrace), flat roof behind low parapet | fixed: added to site zone (`bake_sectors.py` widened) and modelled as matching 2-storey cream pavilion |
| al. Solidarności 72 (`idx=2012`) | h 17.5 m (LoD2), 31 corners, 90 × 16 m, 881 m2 (`u = 65.1..82.1`, `v = -121.7..-31.7`) | separate 90 m residential block running west along al. Solidarności with dark brown ground floor and recessed balcony slots | not ours: neighbour building outside site zone, dressed by map_builder/LoD2; our south block butts against its east end |
| north courtyard service wing (`idx=2019`) | h 4.3 m (OSM tag only), 4 corners, 24 × 9 m, 200 m2 (`u = -85.8..-77.2`, `v = -67.2..-43.6`) | low 1-storey courtyard garage/service bar extending west behind the north end | not ours: neighbour service structure outside site zone, kept by map_builder |
| courtyard kindergarten (`idx=1884`), rear blocks (`2017`, `5775`), Reformed Church (`1677`) | separate polygons west of `v = -55` | independent buildings inside the Muranów courtyard and along al. Solidarności | not ours: separate properties outside site zone, built by map_builder and `churches.gd` |
| metro entrance structure (`idx=5545`) | h 4.3 m (OSM tag only), 3 × 2 m at `u = -4.5..-2.0, v = 31.7..34.5` | Ratusz Arsenał metro lift/entrance across the square | not ours: owned by the metro entrances thread; untouched |

## 3. Facade, base to top

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| east | Skwer Batalionu "Wigry" and ul. Generała Andersa | 90 | refs/kino_muranow/photos/commons_01.jpg, refs/kino_muranow/photos/commons_02.jpg, refs/kino_muranow/photos/commons_07.jpg, refs/kino_muranow/photos/commons_08.jpg, refs/kino_muranow/photos/commons_10.jpg, refs/kino_muranow/photos/commons_11.jpg, refs/kino_muranow/photos/commons_15.jpg, refs/kino_muranow/streetview/8aYyxuX2NMPaSZwMn-80JA_h241.jpg | yes | Stepped cream podium with 9 round-arched shop bays per wing, diagonal step-outs, two grand exterior stairs, projecting cinema front (4 glazed doors, flanking poster boards, red MURANÓW, white KINO, iron roof rail), white stone balustrade, two fluted columns with dark balls, two 2-storey corner pavilions (4 barred ground / 8 narrow upper bays each), two 4-storey taupe-beige residential blocks (9 paired bays = 18 windows each, rusticated ground, belt cornice, Row 2 baluster aprons + hoods, Row 3 framed, string course, Row 4 shorter, no projecting balconies), and giant recessed 3-storey open round gate arch with raised attic and flanking recessed balcony slots |
| south | al. Solidarności | 0 | refs/kino_muranow/photos/commons_05.jpg, refs/kino_muranow/photos/commons_06.jpg, refs/kino_muranow/streetview/2iIrmGsfn6xWH_JU_wLljA_h300.jpg, refs/kino_muranow/streetview/hw59vz9146ne4ST5CYlDZQ_h020.jpg | yes | Two-storey cream South Corner Pavilion (rusticated ground with 2 framed display boards, smooth upper storey with 4 tall rectangular windows, cornice and parapet), 1-storey cream balustraded link wall (1 glazed door + 2 small windows), and blank taupe-beige south return of the south residential block with continuous pale courses and a recessed corner balcony slot beside al. Solidarności 72 |
| west | Muranów courtyard (rear of Andersa 3–7) | 270 | refs/kino_muranow/streetview/Vap5ZF2muJWV_GgcH7585w_h061.jpg, refs/kino_muranow/streetview/Vap5ZF2muJWV_GgcH7585w_h020.jpg, refs/kino_muranow/streetview/Vap5ZF2muJWV_GgcH7585w_h110.jpg | yes | Giant 3-storey open round arch with rusticated stone voussoirs flanked by 1 window column each side (4 floors) and two projecting 2-bay risalits, continuing into 4-storey courtyard wings with rusticated base, belt course, paired/regular casements, and 3 tall vertical glazed staircase strips per block |
| north | ul. Nowolipie / Pałac Mostowskich forecourt | 180 | refs/kino_muranow/photos/commons_12.jpg, refs/kino_muranow/photos/commons_03.jpg | no | Matching 2-storey cream North Corner Pavilion (4 tall upper windows on north face, rusticated ground), 1-storey cream balustraded north link wrapping past the north residential block, and completely blind taupe-beige north gable wall of the north block with wrapping belt/string courses and cornice |

Bay rhythms (`kit_rhythm`):
- Residential blocks east face (9 pairs = 18 bays over ~69 m): `[-0.5, 1, 1, -1.0, 1, 1, -1.0, 1, 1, -1.0, 1, 1, -1.0, 1, 1, -1.0, 1, 1, -1.0, 1, 1, -1.0, 1, 1, -1.0, 1, 1, -0.5]` (9 tightly paired windows per block; `kit_casements` with `Bars.GRID` on Row 1, `kit_tenement_window` `Head.HOOD` with `Bars.THIRDS` + flush white baluster apron strip on Row 2, `kit_casements` with `Bars.THIRDS` + pale trim on Row 3, shorter `kit_casements` with `Bars.MULLION` + pale trim on Row 4).
- Podium arcaded wings (north and south, ~38 m each): `kit_open_arcade(..., n = 9, depth = 1.6, rusticated = true, warm_night = true)`.
- Corner pavilions east face (~14.5 m): ground `[1, 1, 1, 1]` (4 barred casements), upper `[1, 1, 1, 1, 1, 1, 1, 1]` (8 tall narrow casements). Street end (~8.1 m): upper `[1, 1, 1, 1]` (4 tall casements); south ground 2 poster boards, north ground 2 barred casements.
- Courtyard west central risalits (~8.0 m): `[-0.4, 1, 1, -0.4]` (2 wide bays × 4 storeys). Long courtyard wings (~54 m): 3 vertical `kit_stair_strip` towers dividing regular residential bays (`kit_casements` / `kit_panes`, `Bars.MULLION`).

## 4. Roof

Counted from `refs/kino_muranow/3dtiles/kino_muranow_top.png` and `h000`/`h045`/`h135`:
- Both residential blocks carry **flat grey membrane roofs** (`#7e8386`, `y = 28.4 m`) recessed 0.45 m inside a continuous pale-coped parapet (`y = 28.9 m`), with **3 clustered rectangular chimney/ventilation stack groups per block** (6 total, at `u ≈ ±19, ±44, ±67`), each a pale box base topped by grouped dark-capped flues rising ~1.8 m.
- Central gate arch block: flat grey roof deck tucked behind the raised east attic parapet (`y ≈ 30.4 m`).
- Both corner pavilions: flat recessed grey roofs inside cream parapets (`kit_roof_parapet`, `top_y = 18.3 m`) with low vent boxes.
- Podium top: dark cobble-paved walkable terrace (`#7a756c`) edged by white stone balustrades (`kit_attic` `Attic.BALUSTRADE`) along the wings, diagonals and links, and an open black iron railing (`kit_balcony_run` / iron rail) across the central cinema front.

## 5. Colour and material

Sampled from daylight 2025 photos (`commons_01.jpg`–`commons_15.jpg`), keeping wall, accent/trim and frame clearly distinct:
- **Residential blocks**: wall warm taupe-beige `#b7a590` (`KM_BLOCK_WALL`), pale stone trim/surrounds/belt & string courses/cornices `#e4dfd5` (`KM_BLOCK_TRIM`), low concrete plinth `#999995` (`KM_BLOCK_BASE`), crisp white frames `#f0efe9` (`KM_WIN_FRAME`), dark cool glass `PAL_GLASS_DARK` (`#323a40`).
- **Podium & corner pavilions**: warm cream plaster `#e5dec8` (`KM_WALL`), pale cream cornice & balustrades `#ede8dc` (`KM_CORNICE` / `KM_BALUSTER`), grey granite plinth `#8c8b86` (`KM_GREY`), dark cobble terrace `#7a756c` (`KM_TERRACE`), pale granite stair treads `#c9c3b6` (`KM_STEP_STONE`).
- **Gate arch block**: warm limestone `#c7b9a4` (`KM_STONE`) with pale entablature & archivolt `#dfd9cc` (`KM_ARCH_TRIM`).
- **Cinema & square**: red neon `Color(0.86, 0.13, 0.1)` (`KM_RED`), white neon `Color(0.96, 0.95, 0.9)` (`KM_WHITE`), wrought iron & column balls `PAL_IRON` (`#2a2c2f`), fountain bronze `PAL_PATINA_COPPER` (`#6f9a84`), fountain water `#58798a` (`KM_WATER`), parody posters in saturated geometric blocks (no real films or brands).
- **Materials**: one single site mesh in the shared building material (`M_STONE` for masonry/roofs/balustrades/fountain, `M_PANE` for residential & pavilion windows, `M_PAVILION` for cinema entrance doors and arcade vault glow, `M_LAMP` for `MURANÓW`/`KINO` letters, poster gooseneck lamps, festoon bulbs and paper lanterns). Zero new draw calls, materials, lights or MultiMeshes.

## 6. Ground

- **Grand exterior staircases**: two wide granite flights flanking the cinema (`u = -23.9..-11.3` and `u = 11.3..23.5`, matching OSM steps 283 & 94), rising from square ground (`g`) to terrace level (`top`) with a mid-landing, sloped rusticated cream cheek walls and iron handrails.
- **Putti fountain** (`u = -0.3, v = 19.2`, OSM basin ring): round platform (`r = 6.6 m`) up three granite steps on the cinema half and one low kerb on the Andersa half, round stone basin (`r = 5.0 m`) with water, green-bronze scrolled pedestal, 4 putti around a central column, and wide flared bowl (`h = 4.3 m`). Trees kept 1 m clear (`tree_free`).
- **Paved bench strip**: under the straight row of four benches (`KM_BENCH_MID`, aligned by `map_builder.gd` `BENCH_ROWS`).
- **Café garden**: five small square tables with two folding chairs each in front of the left cinema posters (`u = -12.6..-5.2, v = 2.6..6.0`), framed by four dark steel festoon posts (`h = 3.6 m`).
- **Colliders**: podium body (`body`), both residential blocks (`north`, `south`), both corner pavilions (`north_pav`, `south_pav`), and fountain platform; cars are kept out of buildings and fountain while driving freely on ul. Generała Andersa, al. Solidarności and the square edges. Metro entrances and fences across the square are untouched.

## 7. Night and hours

Night check: refs/kino_muranow/street/map_1473768714880693.jpg 2026-12-18 (dusk capture along Andersa; no full close night photo of the residential facades is in refs/ — cinema front festoons, six paper lanterns, red MURANÓW / white KINO letters and warm entrance doors are carried from F's summer-night photo of 2026-11-07 recorded in the v1 spec).
Family: neon and letters, residential grid
Profile: flats_warm (both four-storey residential blocks light flat-by-flat in warm amber via `kit_flat(7.6, true)`; ground-floor podium arcades and cinema lobby glow warm golden through evening; stairwells stay steady on the courtyard face)

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| letters | Cinema entrance fascia: red `MURANÓW` (`u = -0.6`) and flanking white `KINO` (`u = -11.6`, `11.3`) | red `#db211a` and warm white `#f5f2e6` | dusk to dawn | `kit_letters` / `_km_word` (`M_LAMP`) |
| lobby | Cinema glazed entrance doors (`u = -2.4..2.4`) and both 9-bay ground-floor podium arcades (`u = -69.5..-30.7`, `30.1..67.6`) | warm amber-gold (`M_PAVILION`) | dusk to midnight | `kit_lobby` and `kit_open_arcade(..., warm_night := true)` (`M_PAVILION`) |
| edges | Café garden bulb festoons along the front and out to four posts, six hanging paper lanterns, and four poster board gooseneck lamps | warm bulb yellow `#ffd98a` and paper-lantern cream `#ffedd0` | dusk to 01:00 | `_pow_festoon` and `M_LAMP` lantern prisms/lamp heads |
| stairwells | Courtyard (west) face vertical glazed stairwell strips (3 per residential block, 6 total) | steady warm-white | dusk to dawn | `kit_stair_strip(..., cool := false)` |

By day and in rain: morning sun catches the east-facing cream podium, white balustrades and taupe residential blocks while deep shadows fall inside the 18 open arcade arches and the giant central barrel-vaulted gate arch; at dusk the west courtyard warms gold while the east glass mirrors the evening sky; on wet night paving, the red `MURANÓW` neon, warm cinema doors, festoons and golden arcade arches reflect cleanly down the forecourt toward the fountain and ul. Generała Andersa.

## 8. Detail level and budget

L3, triangle budget 16,000 (exception fixed before the build for a ~170 m full multi-building complex: podium with 18 open 3D arcade arches, two grand stairs, two corner pavilions, two 4-storey 18-bay residential blocks, open vaulted gate arch, terrace columns, putti fountain and café garden; set in `check_mesh_quality.gd` `BUDGET` and `check_sites.gd`). One site mesh, shared building material, zero extra draw calls or lights.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| km_podium | stepped OSM 2018 prism + cornice + cobble terrace | 168 × 44 m, `h = 5.1 m` over square | `u = -85.8..82.0, v = -43.7..0.0` | M_STONE `#e5dec8` / `#7a756c` | 1 |
| km_arcades | two `kit_open_arcade` runs, 9 round arches each | 38 × 4.6 m, 1.6 m deep each | `u = -69.5..-30.7`, `30.1..67.6`, `v = -16` | M_STONE `#e5dec8` + M_PAVILION | 1 |
| km_balustrade | `kit_attic` `Attic.BALUSTRADE` + cinema black iron rail | `h = 1.05 m` along square & link edges | terrace rim at `top` | M_STONE `#ede8dc` / `PAL_IRON` | 1 |
| km_stairs | two wide stepped granite flights + sloped grooved cheek walls | 12.2 × 4.2 m each, rising `5.1 m` | `u = -23.9..-11.3`, `11.3..23.5` | M_STONE `#c9c3b6` / `#e5dec8` | 1 |
| km_cinema_front | glazed doors (`kit_lobby`), 4 parody posters + lamps, `MURANÓW` & `KINO` (`M_LAMP`) | 22.6 × 5.1 m | `u = -11.3..11.3, v = 0.0` | M_PAVILION / M_LAMP / M_STONE | 2 |
| km_pavilions | two 2-storey corner pavilions (`7281` south, `10102` north) + `kit_casements` + `kit_roof_parapet` | 14.5 × 8.1 × 9.2 m each | `u = 68.8..83.3`, `-84.2..-69.4` | M_STONE `#e5dec8` + M_PANE | 4 |
| km_columns | two fluted round columns on square pedestals with dark ball finials | `r = 0.34 m`, `h = 6.0 m` | `u = KM_ARCH_U ± 5.2, v = -16.0` | M_STONE `#ede8dc` / `PAL_IRON` | 3 |
| km_blocks | two 4-storey residential block shells (OSM 2014, 2904), flat roofs, 6 chimney clusters | 69 × 12 × 14.5 m over terrace each | `u = -78..-7`, `6..75, v = -39..-26` | M_STONE `#b7a590` / `#7e8386` | 1 |
| km_block_facades | `kit_casements` + `kit_tenement_window` (`Head.HOOD`) in 9 paired bays, baluster aprons, belt/string courses, 6 courtyard `kit_stair_strip` | 18 bays × 4 floors per block east + courtyard | both residential blocks | M_STONE `#e4dfd5` + M_PANE | 1 |
| km_arch | recessed `kit_open_portal` 3-storey open arch + entablature + raised attic + 2 flanking recessed balcony slots | 10.1 m wide, `r = 2.5 m`, `h = 16.0 m` over terrace | `u = -5.7..4.4, v = -36.5..-30.7` | M_STONE `#c7b9a4` / `#dfd9cc` | 3 |
| km_fountain | round stepped platform, stone basin, water, bronze scrolled pedestal, 4 putti, column, flared bowl | `r = 7.4 m`, `h = 4.75 m` | `u = -0.3, v = 19.2` | M_STONE `#6f9a84` / `#58798a` | 5 |
| km_garden_lights | 5 tables, 10 chairs, 4 steel posts, bulb festoons, 6 paper lanterns, paved bench strip | `u = -14..14, v = 0..9` | cinema forecourt + `KM_BENCH_MID` | M_STONE / M_LAMP | 2 |
