# Zajezdnia Tramwajowa Praga (Hala postojowa tramwajów), ul. Kawęczyńska 16A

## 1. Identity

The historic Praga tram depot hall (**Zajezdnia Tramwajowa R-2 Praga**, Hala postojowa tramwajów, built 1922–1925) at **ul. Kawęczyńska 16A**, Praga-Północ, Warszawa (OSM way 136491717, `building=industrial`, historic, ~10,100 m² footprint, game coordinates `x = 2011.5..2188.2`, `z = -2500.7..-2364.6`, centre `(2100, -2433)`). The hall runs WSW–ENE behind the ul. Kawęczyńska street frontage: its **SW front** faces the open tram arrival forecourt off ul. Kawęczyńska / ul. Folwarczna (seen in `refs/kaw/photos/c02.jpg`, `c03.jpg`, `c04.jpg`), its **NE front** faces the eastern turning-loop yard (`refs/kaw/photos/c01.jpg`, 3D Tiles `kaw_h225.png`, `kaw_h270.png`), its **SE side** faces the southern depot track yard (`kaw_h000.png`, `kaw_h315.png`), and its **NW side** faces the narrow service lane behind the brick ruins and tenements along ul. Kawęczyńska (`kaw_h135.png`, `kaw_h180.png`).

> **Note (photo conflict resolved):** The build brief mentions "arched tram doors" on the SW front, whereas all daylight reference photos (`c02.jpg`, `c03.jpg`, `c04.jpg`, `c01.jpg`) and 3D Tiles (`kaw_h045.png`, `kaw_h225.png`) show **tall rectangular (flat-headed) tramway door portals** with dark-brown folding double leaves under a continuous horizontal lintel cornice and panelled attic parapet. Per the SOURCES, NOT MEMORY rule, this spec and build follow the photos.

Five identity features judged first:
1. The **161 × 75 m U-fronted depot hall silhouette**: a vast, low-pitched dark-grey gabled central shed flanked along both 142 m long sides by lower two-storey cream-yellow workshop wings, with a **38 m projecting 4-bay NW-SW shed wing** framing the recessed U-shaped SW tram forecourt.
2. The **four neoclassical corner mansard pavilions** standing proud at all four corners of the complex: two-storey warm cream-yellow render with triple white-framed multi-pane upper windows, bold classical cornices, and steep **two-tier red-orange clay-tile mansard hip roofs** with small central dormers and finials (`c02.jpg`, `c03.jpg`, `c04.jpg`).
3. The **signature roof skylight rhythm** seen from above (`kaw_top.png`): one continuous **121 m bright silver-grey pitched central ridge monitor** running the full length of the main hall, flanked by **two parallel rows of 13 transverse pitched skylight lanterns** (grouped `6 + gap + 7` on both NW and SE slopes), plus **6 transverse skylight lanterns** along the SW 4-bay shed roof.
4. The **rows of tall rectangular tramway door portals** across both end fronts: **4 numbered portals** (`1–4`) on the projecting SW shed front + **10 recessed portals** (`5–14`) across the SW main hall front (`c02.jpg`, `c04.jpg`), and **14 continuous portals** across the full 55 m NE rear front crowned by a shallow cream gable parapet and **central stepped arched crest** (`c01.jpg`, `kaw_h225.png`).
5. The **142 m flanking two-storey cream-yellow workshop wings** with horizontal belt courses, regular bays of paired white-framed casement windows, dark ground-floor workshop openings, tall multi-pane industrial windows along the inner SW forecourt wall (`c02.jpg`), and the **raised cream stairhead/tank tower** projecting above the SE wing roof (`kaw_h000.png`, `kaw_h315.png`).

## 2. Massing

3D check: refs/kaw/3dtiles/kaw_top.png 2026-12-20, checked volume by volume against all eight orbit views `kaw_h000.png`..`kaw_h315.png` and depot photos `c01.jpg`..`c04.jpg`. (All four Street View frames in `refs/kaw/streetview/` stand outside the gated depot yard on ul. Kijowska and ul. Kawęczyńska, showing neighbouring buildings or trees, so face proportions come from `c02`–`c04` and 3D Tiles.)

Local orthogonal frame aligned to OSM way 136491717 (`build/kaw/footprint.txt`):
- Origin `(2010.93, -2431.48)` (West corner), `u` running WSW → ENE `(0.90161, -0.43255)` (`0.0 .. 161.1 m`), `v` running NNW → SSE `(0.43255, 0.90161)` (`0.0 .. 74.6 m`).
- Heights measured from tram cars (~3.3 m tall, overhead wire ~5.5 m) in `c02.jpg`, `c03.jpg`, `c04.jpg` and 3D Tiles orbit angles:
  - Main hall outer eaves `8.6 m`, shallow gable ridge `11.0 m`, central ridge skylight crest `13.0 m` (SW horizontal parapet `8.6 m`; NE gabled parapet `8.6..11.2 m` with central crest to `12.6 m`).
  - SW projecting 4-bay shed: flat dark-grey roof at `8.0 m`, front parapet `8.4 m`, 6 skylight crests to `9.4 m`.
  - Four corner pavilions: two tall storeys to cornice `8.8 m`, steep lower red-tile mansard `8.8..10.6 m`, upper hip cap `10.6..12.3 m` + short finial.
  - Flanking NW and SE two-storey wings: outer eave `7.5 m`, shallow dark-grey sheet roof sloping up to `8.5 m` against the hall; SE wing raised stairhead box (`u = 60..66.5, v = 65.5..74.1`) rising to `11.1 m`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Main central tram hall (`u 38.8..159.8, v 9.7..65.5`) | not mapped in centrum.json | 121 × 56 m low-pitched dark-grey gabled hall (`8.6..11.0 m`) with 121 m bright central ridge skylight (`13.0 m`) and two rows of 13 transverse pitched skylight lanterns (`6 + gap + 7`) | fixed: added from OSM way 136491717 (`footprint.txt`) and 3D Tiles top + orbit views |
| SW 4-bay projecting shed (`u 1.2..38.8, v 9.7..25.3`) | not mapped in centrum.json | 37.6 × 15.6 m flat-roofed tram shed (`8.0 m`, parapet `8.4 m`) projecting along NW side of SW forecourt, 4 tram portals facing SW, 8 tall windows on inner SE wall, 6 transverse roof skylights | fixed: added from `footprint.txt`, `c02.jpg`, `c04.jpg` and `kaw_top.png` |
| Four corner mansard pavilions (West, South, North, East) | not mapped in centrum.json | four ~9.2 × 9.5 m two-storey cream neoclassical pavilions (`8.8 m` cornice) with steep two-tier red-orange tile mansard hip roofs (`12.3 m`) and central dormers projecting at all four corners | fixed: added at exact footprint corners from `footprint.txt`, `c02`–`c04` and 3D Tiles |
| NW and SE flanking workshop wings (`u 9.2..151.8`) | not mapped in centrum.json | two 142 × 8.8 m two-storey cream workshop wings (`7.5 m` outer eave, sloped dark-grey roof to `8.5 m`), plus a 6.5 × 8.6 × 11.1 m raised cream stairhead box on the SE wing at `u 60..66.5` | fixed: added from `footprint.txt`, `kaw_h000`, `kaw_h135`, `kaw_h315` |
| part at 2005, -2466 | h 17.5 m (LoD2), 30 corners, 45 × 31 m, 812 m² | 4-storey L-shaped cream neoclassical admin/residential building with red roof at ul. Kawęczyńska 16 (NW of depot) | not ours: stands outside kaw footprint (`v ≈ -34`); left to the city |
| part at 2078, -2502 | h 14.2 m (LoD2), 20 corners, 26 × 15 m, 335 m² | 4-storey grey tenement facing ul. Kawęczyńska (NW of depot) | not ours: stands outside kaw footprint (`v ≈ -35`); left to the city |
| part at 2034, -2481 | h 10.9 m (LoD2), 13 corners, 20 × 15 m, 261 m² | 3-storey tenement along ul. Kawęczyńska (NW of depot) | not ours: stands outside kaw footprint (`v ≈ -35`); left to the city |
| part at 2063, -2480 | h 10.9 m (LoD2), 8 corners, 19 × 13 m, 237 m² | brick outbuilding/annex NW of the depot lane | not ours: stands outside kaw footprint (`v ≈ -21`); left to the city |
| part at 2074, -2485 | h 7.6 m (LoD2), 9 corners, 23 × 6 m, 143 m² | low brick ruin wing NW of the depot lane | not ours: stands outside kaw footprint (`v ≈ -21`); left to the city |
| part at 2035, -2464 | h 4.3 m (OSM tag only), 10 corners, 12 × 6 m, 67 m² | low yard annex behind Kawęczyńska 16 | not ours: stands outside kaw footprint (`v ≈ -19`); left to the city |
| part at 2117, -2493 | h 4.3 m (OSM tag only), 4 corners, 6 × 3 m, 17 m² | tiny shed along the NW brick ruin courtyard | not ours: stands outside kaw footprint (`v ≈ -10`); left to the city |

## 3. Facade, base to top

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| south-west | SW tram forecourt & ul. Kawęczyńska approach | 315 | refs/kaw/photos/c02.jpg, refs/kaw/photos/c03.jpg, refs/kaw/photos/c04.jpg | yes | U-shaped forecourt framed by West & South two-tier red-mansard corner pavilions (3 triple white 6-pane upper windows, central door on West, 2 tall brown garage portals on South), projecting 4-bay tram shed (`1–4` numbered rectangular dark/brown portals under panelled attic + 8 tall multi-pane industrial windows on its inner SE wall), recessed 10-bay main hall front (`5–14` rectangular portals under horizontal panelled parapet with ridge skylight peeking behind), and 7-bay two-storey inner SE wing wall |
| north-east | East tram turning loop & workshop yard | 135 | refs/kaw/photos/c01.jpg | yes | 14 continuous tall rectangular tramway portals across 55 m between North & East red-mansard corner pavilions, continuous horizontal lintel cornice, shallow gabled cream parapet following the hall roof slope with recessed panels, and a small central stepped classical crest with an arched dark lunette panel (modern state confirmed on 3D Tiles `kaw_h225.png`, `kaw_h270.png`) |
| south-east | South depot service track yard & Kijowska allotments | 45 | none (gated depot yard; Kijowska Street View blocked by trees; read from 3D Tiles kaw_h000.png and kaw_h315.png) | no | 142 m two-storey cream workshop wing between South & East red-mansard pavilions: dark plinth, horizontal belt course, projecting eave cornice, regular rhythm of ~32 bays of paired white-framed upper windows and taller ground workshop doors/windows, interrupted at `u 60..66.5` by the raised cream stairhead box with 2 tall stair windows |
| north-west | Service lane behind Kawęczyńska brick ruins & tenements | 225 | refs/kaw/photos/c04.jpg | no | West pavilion return & receding 142 m two-storey cream workshop wing (west end visible on left edge of `c04.jpg`, full length verified on `kaw_h135.png`, `kaw_h180.png`): belt course, eave cornice, ~32 regular window bays on upper floor, ground workshop windows and two subtle framed service entries |

Facade build rules per front (kit parts only; no private facade helpers):
- **SW Forecourt (Hero)**:
  - **West pavilion SW face** (`9.0 m`, `c04.jpg`): dark terracotta plinth (`0..0.6 m`), cream render, `kit_rhythm` `[1, 1, 1]` for 3 bays — ground floor left & right `kit_casement` (`Bars.GRID`, white frames) + central brown `kit_door`, bold horizontal belt cornice (`kit_ledge` at `y = 4.3 m`), upper floor 3 `kit_casement` (`Bars.CROSS`, white frames, `trim = pale cream`), projecting classical main cornice (`kit_cornice` at `y = 8.4 m`).
  - **South pavilion SW face** (`9.0 m`, `c02.jpg`, `c03.jpg`): ground floor 2 wide tall brown double tram/service doors (`kit_door` × 2, `hw = 1.45 m`, `h = 3.8 m`) under a proud lintel cornice (`y = 4.3 m`), upper floor `kit_rhythm` `[1, 1, 1]` with 3 `kit_casement` (`Bars.CROSS`, white frames), projecting classical main cornice (`y = 8.4 m`).
  - **SW 4-Bay Shed front** (`15.6 m`, `c02.jpg`, `c04.jpg`): `kit_depot_bays` with `n = 4`, `y0 = 0.0`, `y1 = 5.8`, `attic_top = 8.4`, dark interior recess, brown folding door leaves (`open_bays = [0, 1, 3]`), crisp white track-number plaques, and 4 recessed attic panels with slim pilasters.
  - **SW 4-Bay Shed inner SE wall** (`37.6 m`, `c02.jpg`): `kit_rhythm` `[1, 1, 1, 1, 1, 1, 1, 1]` (8 tall industrial windows, `h = 4.6 m`, `hw = 1.15 m`, `Bars.GRID`, pale steel frames) between cream piers, under a continuous cream cornice (`kit_ledge`) and `kit_shade`.
  - **SW Main Hall recessed front** (`40.2 m`, `c02.jpg`): `kit_depot_bays` with `n = 10`, `y0 = 0.0`, `y1 = 5.8`, `attic_top = 8.6`, dark recess with warm interior glow on open tracks (`open_bays = [1, 2, 4, 5, 7, 8]`), brown folding doors, white track plaques, and 10 panelled parapet bays.
  - **SE Wing inner forecourt wall** (`29.3 m`, `c02.jpg`, `kaw_h135.png`): 2-storey cream wall with belt course, `kit_rhythm` `[1, 1, 1, 1, 1, 1, 1]` (7 bays of `kit_casement` `Bars.CROSS` on upper floor + ground windows and 2 workshop doors).
- **NE Rear Front (Hero)**:
  - **North & East pavilion NE faces** (`~9.6 m` each, `kaw_h225.png`, `kaw_h270.png`): matching two-storey cream neoclassical treatment, `kit_rhythm` `[1, 1]` (2 wide paired/grouped bays per floor: `kit_casement` `Bars.CROSS`, ground door + window), bold belt course & classical cornice.
  - **NE Main Hall front** (`54.9 m`, `kaw_h225.png`, `c01.jpg`): `kit_depot_bays` with `n = 14`, `y0 = 0.0`, `y1 = 5.8`, `attic_top = 8.6` (`open_bays = [2, 3, 6, 7, 10, 11]`), topped by a shallow cream gabled attic parapet rising from `8.6 m` at the pavilions to `11.2 m` at the central ridge, crowned at `v = 37.6` by the **central stepped classical crest** (`7.6 m` wide, `11.2..12.6 m` tall) with a semicircular arched dark lunette panel (`_arch_panel`).
- **SE Outer Wing (`142.3 m`, `kaw_h000.png`, `kaw_h315.png`)**:
  - Continuous dark plinth (`kit_ledge`), belt course at `y = 4.0 m`, projecting eave cornice at `y = 7.4 m` with `kit_shade`.
  - SW section (`u 9.5..59.5`, `50 m`): `kit_rhythm` of 12 bays (`[1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1]`), upper floor `kit_casement` (`Bars.CROSS`, white frames), ground floor alternating workshop windows and 3 wide dark service doors (`kit_door`).
  - Raised stairhead risalit (`u 60.0..66.5`, `y 0..11.1 m`): projecting cream volume with 2 tall `kit_casement` stair windows (`Bars.CROSS`), ground entry door, and coping parapet.
  - NE section (`u 66.5..151.8`, `85.3 m`): `kit_rhythm` of 20 bays, upper floor `kit_casement` (`Bars.CROSS`, white frames), ground floor alternating workshop windows and 4 dark service doors.
- **NW Outer Wing (`142.1 m`, `c04.jpg`, `kaw_h135.png`, `kaw_h180.png`)**:
  - Continuous plinth, belt course (`y = 4.0 m`), eave cornice (`y = 7.4 m`), `kit_rhythm` of 30 bays across `142 m` with `kit_casement` (`Bars.MULLION`, white frames) on upper floor and workshop windows + 3 dark service portals on ground floor.

## 4. Roof

Read from `refs/kaw/3dtiles/kaw_top.png` and `kaw_h000.png`..`kaw_h315.png`:
- **Main hall low-pitched gable roof (`u 38.8..159.8, v 9.7..65.5`)**: dark charcoal-grey felt/bitumen membrane (`#484d52`), eaves at `8.6 m` along both flanking wing joins, gentle pitch rising to central ridge at `v = 37.6`, `y = 11.0 m`.
- **Central continuous ridge skylight (`kit_rooflight`)**: one uninterrupted `120.0 m` pitched glazed skylight monitor running along `v = 37.6` (`u = 39.3..159.3`, `half_width = 2.6 m`, `rise = 2.0 m`, ridge at `13.0 m`), clad in bright pale silver-grey ribbed glazing (`#aab7c0` with `PAL_ALUMINIUM` ribs every `4.0 m`).
- **Two rows of 13 transverse pitched skylight lanterns (`kit_shed_lantern`)**:
  - **NW slope row** (`v = 17.8`, spanning `v = 13.5..22.1`): **13 lanterns** arranged as `6` (SW half, `u = 43.5..88.5`, pitch `9.0 m`) + central fire-wall bay gap (`~13.5 m`) + `7` (NE half, `u = 102.0..153.0`, pitch `8.5 m`). Each lantern is `3.8 m` wide along `u`, `8.6 m` long along `v`, rising `1.45 m` above the sloped roof plane.
  - **SE slope row** (`v = 57.4`, spanning `v = 53.1..61.7`): **13 matching lanterns** mirrored symmetrically (`6 + gap + 7`) at the exact same `u` stations.
- **SW 4-bay shed flat roof (`u 1.2..38.8, v 9.7..25.3`, `y = 8.0 m`)**: dark charcoal-grey flat roof deck carrying **6 transverse pitched skylight lanterns** (`kit_shed_lantern`, `u = 7.0..34.0`, pitch `5.4 m`, `v = 13.0..21.5`, `2.6 m` wide × `8.5 m` long, `1.2 m` rise, light silver-grey glazing).
- **Four corner pavilion roofs**: iconic **two-tier red-orange clay-tile mansard hip roofs** (`#b54d38`): steep lower mansard frustum (`y = 8.8..10.6 m`, inset `1.15 m`), subtle curb ledge (`PAL_ROOF_DARK`), shallower upper hip frustum (`y = 10.6..12.3 m`), tiny iron finial spike (`12.3..13.0 m`), and **small pitched box dormers** (`kit_dormer`, 2 per pavilion facing the outer/yard fronts = 8 dormers total).
- **Flanking NW & SE wing roofs (`y = 7.5..8.5 m`)**: smooth dark zinc-grey shed roofs (`#5f656a`) sloping gently down toward the outer eaves, with the SE raised stairhead flat roof at `11.1 m` and subtle metal ridge flashing/parapet copings.

## 5. Colour and material

Sampled from daylight photos `c02.jpg`, `c03.jpg`, `c04.jpg` and 3D Tiles `kaw_top.png`, calmed to the game's palette while keeping wall, accent, and frame clearly separated (>15% lightness/hue gap):
- **Wall**: warm historic Praga cream-yellow render `#e5daab` (recessed parapet panels & belt courses `#d5c892`, dark terracotta-brown base plinth `#6c4a3e`).
- **Accent**: vibrant terracotta red-orange clay roof tiles `#b54d38` (mansard pavilions) and dark timber-brown folding tramway doors `#52362a` (with deep dark depot interior `#1e2024`).
- **Frames & Roof**: crisp white multi-pane window frames `PAL_WHITE_STONE` (`#ebe8df`), dark window glass `PAL_GLASS_DARK` (`#323a40`), charcoal-grey main hall bitumen roof `#484d52`, mid zinc-grey side wing roofs `#646b70`, and bright silver-blue ribbed skylight glazing `#a8b6c0` with `PAL_ALUMINIUM` framing.
- All geometry merges into the single shared city building surface (`M_STONE`, `M_PANE`, `M_PAVILION`, `M_GLASS_ROOF`): zero new materials, zero lights, zero extra draw calls.

## 6. Ground

- **SW U-shaped tram forecourt**: open level yard (`u = 1.2..38.8, v = 25.3..65.5`) framed by the projecting 4-bay shed, recessed 10-bay main hall, and inner SE wing. No fake concrete box fills the open forecourt — the city's tram yard surface stays open right up to the depot doors.
- **Plinth & foundation skirt**: continuous `0.6 m` dark-brown plinth band around all exterior walls and corner pavilions, with walls extending `0.5 m` below minimum perimeter terrain height (`foot`) so nothing floats.
- **Collision**: exact solid `_collide` rectangles covering the main hall, SW 4-bay shed, NW & SE flanking wings, and all four corner pavilions — leaving the U-shaped SW tram forecourt fully drivable right up to the depot portals!

## 7. Night and hours

Night check: no night photo (no night photo in refs/kaw/), family default
Family: screens and shop glass, floodlit stone
Profile: industrial

After dark, the Praga tram depot reads unmistakably as an active all-night transit shed: selected open tramway portal bays along both the SW forecourt (tracks 1–14) and NE turning loop glow with steady warm-amber interior depot light (`M_PAVILION`), scattered low workshop windows along the 142 m side wings and corner pavilions glow softly under the `industrial` profile, and a subtle warm wash (`FLOOD_SOFT`) catches the cream-yellow classical corner pavilions and cornices without ever outshining the glowing tram bays or lit windows.

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | open tramway portal bays on SW 4-bay shed, SW 10-bay hall front, and NE 14-bay hall front | warm `#e8be78` | all night | kit_depot_bays(..., open_bays) (`M_PAVILION`) |
| flood | historic neoclassical corner pavilions and cream depot fronts | soft cream `FLOOD_SOFT` | all night | kit_flood(FLOOD_SOFT) |

By day and in rain: Morning sun lights the 14-bay NE rear front, central gablet crest, and SE workshop wing; afternoon and golden-hour sun turns the cream-yellow SW forecourt walls and red-orange mansard tiles warm amber while the 121 m silver ridge skylight catches the sky; in rain at night the wet tram yard reflects the row of warm glowing tramway bays.

## 8. Detail level and budget

L2, triangle budget `6000` (exception: 161 × 75 m historic tram depot complex with a ~10,100 m² footprint, four two-tier mansard corner pavilions with dormers, two 142 m workshop wings, 28 tramway door portals across both ends, a 121 m ribbed central ridge skylight, and 32 transverse pitched roof skylight lanterns — equivalent to four city blocks of historic industrial frontage). Planned with `tools/facade_budget.py` before build (~5,250 estimated + ~14% margin = `6000`):

```sh
python3 -I tools/facade_budget.py depot_bays:1:4 depot_bays:1:10 depot_bays:1:14 shed_lantern:32 casement_dressed:140 --base=2200 --budget=6000
```

Shots to verify: `tools/turntable.sh kaw`, `tools/closeups.sh kaw`, `tools/refs_compare.py kaw`, and side-by-side comparison sheets in `build/kaw/sheet_*.png` (SW forecourt, NE rear front, SE wing, NW wing, and top/roof).

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| main_hall_shell | gabled prism (`_wall` + pitched dark roof slopes + NE shallow gable parapet + central stepped arched crest) | 121.0 × 55.8 × 8.6..11.0 m (crest 12.6 m) | `u 38.8..159.8, v 9.7..65.5` | M_STONE cream walls, dark charcoal roof | main tram depot hall silhouette |
| sw_shed_shell | flat-roofed shed prism + parapet coping + 8 tall `kit_casement` (`Bars.GRID`) on inner SE forecourt wall | 37.6 × 15.6 × 8.0 m (parapet 8.4 m) | `u 1.2..38.8, v 9.7..25.3` | M_STONE cream & dark roof, M_PANE | SW 4-bay projecting shed & U-forecourt |
| corner_pavilions | 4 two-storey rectangular pavilions with two-tier red-tile mansard hip roofs, finials, 8 `kit_dormer`, `kit_casement` (`Bars.CROSS`), `kit_door`, `kit_ledge`, `kit_cornice` | 4 × (~9.2 × 9.5 × 8.8..12.3 m) | West, South, North, East corners of footprint | M_STONE cream & red tile, M_PANE white frames | 4 red-mansard neoclassical pavilions |
| side_wings | NW & SE 142 m two-storey workshop wings with sloped zinc-grey roofs, SE raised stairhead box (`11.1 m`), `kit_casement`, `kit_door`, `kit_ledge`, `kit_cornice`, `kit_shade` | 2 × (142.2 × 8.8 × 7.5..8.5 m) + stairhead 6.5 × 8.6 × 11.1 m | `v 0.7..9.7` (NW) and `v 65.5..74.1` (SE) | M_STONE cream & zinc roof, M_PANE white frames | flanking 2-storey workshop wings & stairhead |
| tram_portals | `kit_depot_bays` on SW 4-bay shed (`n=4`), SW main hall (`n=10`), and NE main hall (`n=14`) with brown folding doors, white track plaques, panelled attic parapets, and warm night glow | 15.6 m + 40.2 m + 54.9 m × 8.4..8.6 m | SW shed (`u 1.2`), SW hall (`u 38.8`), NE hall (`u 159.8`) | M_STONE cream/brown/dark, M_PAVILION warm bays | 28 rectangular tramway door portals |
| ridge_skylight | `kit_rooflight` continuous ribbed central ridge monitor | 120.0 × 5.2 × 2.0 m (crest 13.0 m) | `u 39.3..159.3, v 37.6` | M_GLASS_ROOF pale silver-blue, M_STONE aluminium | iconic 121 m silver central ridge band |
| transverse_lanterns | 32 `kit_shed_lantern` pitched skylight monitors (13 NW `6+gap+7`, 13 SE `6+gap+7`, 6 SW shed) | 26 × (3.8 × 8.6 × 1.45 m) + 6 × (2.6 × 8.5 × 1.2 m) | NW & SE hall roof slopes + SW shed flat roof | M_GLASS_ROOF silver-grey, M_STONE dark metal | signature rows of roof skylight lanterns |
