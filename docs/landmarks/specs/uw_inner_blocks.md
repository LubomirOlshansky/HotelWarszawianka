# UW campus, the inner blocks (eight kept skins): spec

Written 2026-12-17 (F: the blocks behind the Wizytki church and on the campus lawns had "very random windows") from Google 3D Tiles (Cesium ion, `refs/uw_west`, `uw_east`, `uw_north`), Street View (`refs/uw_sv`, `refs/uw_sv_n`, 2011-2024 panoramas inside the campus lanes), F's 21 campus photos of 15 Nov 2026 (`refs/uw_campus/f_photos`) and the LoD2 heights read from `lod2.bin`. Code: `game/scripts/landmarks/uw_campus.gd`, one data row per block (`UWB`) and one grammar (`_build_uw_block`). The gate, Uruski, the Old Library, Kazimierzowski, the Auditorium Maximum and the old computer centre stay their own models (spec `uw_kampus.md` and the others).

## 1. Identity
1. A cream or white three-storey classical block on a **rusticated ground floor** with round-headed windows (Street View: the Collegium Iuridicum and the Szkoła Główna fronts).
2. First-floor windows with sills and heads, tall ones over **stone balustrades**, between **giant pilasters** on the grander blocks.
3. Plainer upper windows, a deep **cornice**.
4. Hipped sheet roofs, pale blue or weathered dark, with end pavilions, chimney stacks and rows of roof windows (rows of `krakowskie_rows.gd`, 2026-12-26). Only the Pawilon Mineralogiczny keeps its LoD2 roof.

## 2. Massing
Since 2026-12-26 walls and roof of every block but the Pawilon Mineralogiczny are rows of `krakowskie_rows.gd`, cut from the laser roofs; `UWB_FACES` gives the long sides corner to corner. The front is a 0.4 m slab 10 cm proud of the outline on every face of 12 m or more (the short ends stay LoD2's).

3D check: refs/uw_west/3dtiles/uw_west_top.png 2026-12-17 (also uw_east_top.png, uw_north_top.png; eight orbits each): footprints, ranges and heights agree with the LoD2 outlines; checked again with refs/kp_uw/3dtiles/kp_uw_top.png 2026-12-26, which showed sheet roofs where the skins had red tile.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Collegium Iuridicum I (`uw_poseminaryjny`) | OSM "Wydział Prawa i Administracji UW", 67 x 14 m, LoD2 wall top 16.4 m over ground | pale blue sheet, eaves 18.9 m, ridge 21.5 m, two pavilions, nine roof windows a slope | fixed: was red tile |
| Szkoła Główna (`uw_szkola_glowna`) | OSM "Wydział Archeologii UW", wall 16.7 m | off-white hall-deep block, blue sheet hip to 23.4 m, gabled entrance bay | fixed: was yellow under red tile |
| Gmach Porektorski (`uw_porektorski`) | OSM "Wydział Kultur Azji i Afryki", wall 15.4 m | dark sheet, eaves 18 m, ridge 20.9 m, two pavilions, long stacks | fixed: was red tile |
| Gmach Pomuzealny (`uw_pomuzealny`) | OSM "Wydział Historii UW", wall 16.9 m | dark sheet, eaves 23.2 m, ridge 26.9 m, two pavilions, eight dormers | fixed |
| Gmach Audytoryjny (`uw_audytoryjny`) | OSM "Wydział Nauk Politycznych...", wall 17.8 m | pale blue sheet, eaves 23.5 m, pavilion ridges 28.7 m with a lantern box, glass strips | fixed |
| Pawilon Mineralogiczny (`uw_mineralogiczny`) | OSM "Wydział Polonistyki UW", wall 16.6 m | cream block, red roof (uw_east h270) | match; front rebuilt |
| Szkoła Języków Obcych (`uw_jezyki`) | OSM "Centrum Nauczania Języków Obcych UW", wall 19 m | rose house of four storeys, blue sheet hip to 25.6 m | fixed: own windows on all sides |
| Two houses of the archive yard (`uw_oficyny`) | plain blocks | white lean-to house at 18.7 to 20 m, flat glass-fronted pavilion at 14.1 m | fixed |
| Old Library (`stara_buw`, front in [uw_kampus.md](uw_kampus.md) section 4) | OSM block 24881931, 46 x 25 m | flat dark felt inside a verdigris rim, 23.9 to 25.2 m, three raised skylights, rows of white vents | fixed: was a green copper LoD2 roof; the flanks and the east side are modelled all the way now |
| Pałac Uruskich (`uruski`, front in uw_kampus.md) | LoD2 mass kept | laser: the front 14 m, the end pavilions 17 m over the street; the north court wing under dark felt | fixed: the front stood 2.5 to 3.5 m too high |
| Szpital św. Rocha (`uw_roch`) | now rebuilt whole from rows | see [kp_row.md](kp_row.md) | fixed: moved to its own row table 2026-12-26 |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| lawn side (long faces) | the campus lanes and lawns | 0 | refs/uw_sv/streetview/DhJB3aDxr-CFUJqqBffQdg_h180.jpg (Collegium Iuridicum I's long front), refs/uw_sv/streetview/3lLweJZAxl_z8nXhSBXDLQ_h000.jpg | yes | rusticated base with round-headed windows in archivolts, balustraded first-floor windows between pilasters, plain second-floor windows, cornice |
| back and court faces | the same grammar | 180 | refs/uw_sv/streetview/CAoSF0NJSE0wb2dLRUlDQWdJRHF6Y2ZTcXdF_h090.jpg (a plain court wall by the Szkoła Języków Obcych) | no | plainer in life; the grammar is kept so no wall is left with the random LoD2 window grid |

- **Bay rhythm (`kit_window_grid`)**: bay width per block (`bay` 3.6-3.9 m), one window per bay per floor, giant pilasters between bays where `pilasters`.
- **Storeys**: base 4.6 m (bands every 0.55 m, ledge); `floors` storeys of (eave - 4.6 - 1.0) / floors; cornice 1.0 m.

## 4. Roof
Rows of `krakowskie_rows.gd`: main body and end pavilions hipped at one height, sheet blue #9caab6 or brown-grey #6e6a69; eaves reach 0.72 m to cover the cornice.

## 5. Colour and material
Plaster from the block's `wall` (cream #e6dcba, yellow #e6cf86, ...), trim #f4f0e4, glass PAL_GLASS_DARK, all M_STONE.

## 6. Ground
Colliders follow the rows.

## 7. Night and hours
Night check: no night photo of the campus blocks (Street View is day), family default.
Family: floodlit stone
Profile: public_dark (institutional blocks lit by chance, `_lit`)

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | - | - | - | panes lit by chance by `kit_window`, no floodlight |

By day and in rain: the pale plaster takes the low winter sun on the lawn faces; in rain at night the wet lanes reflect a few lit lecture rooms.

## 8. Detail level and budget
L2. Budgets (`check_mesh_quality.gd`, measured + 10 %): uw_poseminaryjny 12500, uw_szkola_glowna 9500, uw_porektorski 10500, uw_pomuzealny 9600, uw_audytoryjny 9500, uw_mineralogiczny 6000, uw_jezyki 1700, uw_oficyny 1600, stara_buw 7200 (fronts all round; replaces the 5000 in uw_kampus.md). Exception over L2: 50 to 67 m blocks with a grammar window in every bay on all four sides. No draw calls added.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| front_slab | kit_wall, kit_bands, kit_ledge | per face | every face of 12 m or more | cream or yellow plaster | the base that hides LoD2's random window grid |
| arched_row | kit_window_grid Win.ARCHED | one per bay | ground floor | stone trim | the campus's round-headed ground windows |
| floor_rows | kit_window_grid Win.SILL_HEAD, SILL | one per bay per floor | upper floors | stone trim | the first floor with heads, the rest sills |
| balconies | kit_balcony Balcony.STONE | one per bay | first floor | stone | the balustrades under the tall windows |
| pilasters | kit_pilaster | between bays | first floor to the cornice | stone | the giant order |
| cornice | kit_ledge, kit_cornice | whole face | the eave | stone | the deep top |
| library_roof | flat felt, rim, skylights, vents | 46 x 25 m | over the Old Library | dark felt, verdigris, glass | seen from above |
| library_flanks | pilasters, arched windows, busts | bays of about 4.6 m | the Old Library's three other sides | pale stone | the busts between the windows |
