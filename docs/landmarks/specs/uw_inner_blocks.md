# UW campus, the inner blocks (eight kept skins): spec

Written 2026-12-17 (F: the blocks behind the Wizytki church and on the campus lawns had "very random windows") from Google 3D Tiles (Cesium ion, `refs/uw_west`, `uw_east`, `uw_north`), Street View (`refs/uw_sv`, `refs/uw_sv_n`, 2011-2024 panoramas inside the campus lanes), F's 21 campus photos of 15 Nov 2026 (`refs/uw_campus/f_photos`) and the LoD2 heights read from `lod2.bin`. Code: `game/scripts/landmarks/uw_campus.gd`, one data row per block (`UWB`) and one grammar (`_build_uw_block`). The gate, Uruski, the Old Library, Kazimierzowski, the Auditorium Maximum and the old computer centre stay their own models (spec `uw_kampus.md` and the others).

## 1. Identity
1. A cream or white three-storey classical block on a **rusticated ground floor** with round-headed windows (Street View: the Collegium Iuridicum and the Szkoła Główna fronts).
2. First-floor windows with sills and heads, tall ones over **stone balustrades**, between **giant pilasters** on the grander blocks.
3. Plainer upper windows, a deep **cornice**.
4. The blocks keep the LoD2 mass, roof and skin colour (grey zinc, red tile or copper as in `shared.gd` SKINS).

## 2. Massing
Every block keeps the LoD2 mass (kept skin); the front is a 0.4 m slab 10 cm proud of the outline on every face of 12 m or more (the short ends stay LoD2's).

3D check: refs/uw_west/3dtiles/uw_west_top.png 2026-12-17 (also uw_east_top.png, uw_north_top.png; eight orbits each): footprints, ranges and heights agree with the LoD2 outlines; roof colours are the skins'.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Collegium Iuridicum I (`uw_poseminaryjny`) | OSM "Wydział Prawa i Administracji UW", 67 x 14 m, LoD2 wall top 16.4 m over ground | long three-storey block with arched ground floor, balustrades and pilasters (uw_west h270) | match; front rebuilt |
| Szkoła Główna (`uw_szkola_glowna`) | OSM "Wydział Archeologii UW", wall 16.7 m | yellow block, red roof (uw_west top, uw_east h270) | match; front rebuilt |
| Gmach Porektorski (`uw_porektorski`) | OSM "Wydział Kultur Azji i Afryki", wall 15.4 m | cream block with red roof (uw_east h270) | match; front rebuilt |
| Gmach Pomuzealny (`uw_pomuzealny`) | OSM "Wydział Historii UW", wall 16.9 m | pale long block, grey zinc roof (uw_west h090) | match; front rebuilt |
| Gmach Audytoryjny (`uw_audytoryjny`) | OSM "Wydział Nauk Politycznych...", wall 17.8 m | pale long block, grey roof (uw_west h270) | match; front rebuilt |
| Pawilon Mineralogiczny (`uw_mineralogiczny`) | OSM "Wydział Polonistyki UW", wall 16.6 m | cream block, red roof (uw_east h270) | match; front rebuilt |
| Szkoła Języków Obcych (`uw_jezyki`) | OSM "Centrum Nauczania Języków Obcych UW", wall 19 m | small pale block; all faces under 12 m | match; ends left LoD2's (grammar ready) |
| Szpital św. Rocha (`uw_roch`) | OSM "Instytut Kultury Polskiej UW", wall 17 m | white ranges round a court, red and zinc roofs (uw_west top) | match; front rebuilt |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| lawn side (long faces) | the campus lanes and lawns | 0 | refs/uw_sv/streetview/DhJB3aDxr-CFUJqqBffQdg_h180.jpg (Collegium Iuridicum I's long front), refs/uw_sv/streetview/3lLweJZAxl_z8nXhSBXDLQ_h000.jpg | yes | rusticated base with round-headed windows in archivolts, balustraded first-floor windows between pilasters, plain second-floor windows, cornice |
| back and court faces | the same grammar | 180 | refs/uw_sv/streetview/CAoSF0NJSE0wb2dLRUlDQWdJRHF6Y2ZTcXdF_h090.jpg (a plain court wall by the Szkoła Języków Obcych) | no | plainer in life; the grammar is kept so no wall is left with the random LoD2 window grid |

- **Bay rhythm (`kit_window_grid`)**: bay width per block (`bay` 3.6-3.9 m), one window per bay per floor, giant pilasters between bays where `pilasters`.
- **Storeys**: base 4.6 m (bands every 0.55 m, ledge); `floors` storeys of (eave - 4.6 - 1.0) / floors; cornice 1.0 m.

## 4. Roof
The skins' (LoD2). No change.

## 5. Colour and material
Plaster from the block's `wall` (cream #e6dcba, yellow #e6cf86, ...), trim #f4f0e4, glass PAL_GLASS_DARK, all M_STONE.

## 6. Ground
The mass is LoD2's; no collider is added.

## 7. Night and hours
Night check: no night photo of the campus blocks (Street View is day), family default.
Family: floodlit stone
Profile: public_dark (institutional blocks lit by chance, `_lit`)

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | - | - | - | panes lit by chance by `kit_window`, no floodlight |

By day and in rain: the pale plaster takes the low winter sun on the lawn faces; in rain at night the wet lanes reflect a few lit lecture rooms.

## 8. Detail level and budget
L2. Budgets (`check_mesh_quality.gd`, measured + 10 %): uw_poseminaryjny 9800, uw_szkola_glowna 3200, uw_porektorski 6400, uw_pomuzealny 7600, uw_audytoryjny 5500, uw_mineralogiczny 6000, uw_jezyki 700, uw_roch 5800. No draw calls added.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| front_slab | kit_wall, kit_bands, kit_ledge | per face | every face of 12 m or more | cream or yellow plaster | the base that hides LoD2's random window grid |
| arched_row | kit_window_grid Win.ARCHED | one per bay | ground floor | stone trim | the campus's round-headed ground windows |
| floor_rows | kit_window_grid Win.SILL_HEAD, SILL | one per bay per floor | upper floors | stone trim | the first floor with heads, the rest sills |
| balconies | kit_balcony Balcony.STONE | one per bay | first floor | stone | the balustrades under the tall windows |
| pilasters | kit_pilaster | between bays | first floor to the cornice | stone | the giant order |
| cornice | kit_ledge, kit_cornice | whole face | the eave | stone | the deep top |
