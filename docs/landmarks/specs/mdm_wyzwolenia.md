# MDM Aleja Wyzwolenia (Osiedle Latawiec)

Site `mdm_wyzwolenia` in `landmarks/srodmiescie.gd`. Real address: Aleja Wyzwolenia 3–18 (Osiedle Latawiec, MDM III), Śródmieście Południowe, Warsaw; game footprint `x = -326..-77`, `z = 1519..1624`, framing both the north (south-facing) and south (north-facing) sides of Aleja Wyzwolenia between Plac Zbawiciela and Plac Na Rozdrożu. Identity confirmed on Street View `refs/mdm_wyzw/streetview/BFoMUD5IW_k86iPLlHYOCg_h000.jpg` (blue street plaques `Wyzwolenia`, `8`, and `Służewska` on the NE gateway arch piers). Surveyed on 18 December 2026 from local 3D Tiles (`refs/mdm_wyzw/3dtiles/`) and 24 Street View frames (`refs/mdm_wyzw/streetview/`).

## 1. Identity

1. Elongated hexagonal ("kite" / *Latawiec*) symmetrical enclosure framing Aleja Wyzwolenia's green boulevard: two 111 m straight central apartment ranges (`n_long`, `s_long`), four bent corner pavilions (`nw_wing`, `ne_wing`, `sw_wing`, `se_wing`) narrowing the street into tight western and eastern throats, and four pale cream gateway pavilions bridging cross-streets.
2. Two-storey horizontally rusticated cream plaster base over a warm ochre sandstone plinth, opening into tall round-headed rusticated arcades along the narrow west and east throats and four monumental round-headed drive-through carriage archways (`bramy`) over ul. Natolińska, ul. Służewska, ul. Sempołowskiej and ul. Czerwijowskiego, topped by stone-balustrade balconies.
3. Three upper storeys clad in warm reddish-brown / dark clinker brick on the boulevard-facing street fronts, divided by crisp white/cream horizontal string courses and continuous vertical cream window-surround strips with white window frames and dark wrought-iron French balconettes.
4. Continuous steep terracotta-red tiled mansard/hipped roofs sloping up to pale grey zinc upper ridge decks, punctuated by pale dormers along the eaves.

## 2. Massing

3D check: refs/mdm_wyzw/3dtiles/mdm_wyzw_top.png 2026-12-18, checked against all eight orbit views (`mdm_wyzw_h000.png`..`mdm_wyzw_h315.png`) and `tools/massing_parts.py -360,1500,-100,1620 --min-h=8 --heights` (plus the two symmetric eastern wings centred at x = -97).

All ten Latawiec blocks share one uniform cornice height (~20.8 m above ground, six wall storeys including ground + mezzanine + three upper brick/cream storeys + top attic/cornice zone) under steep red-tile mansard roofs peaking at ~24.8 m with a ~3.2 m inset pale grey zinc upper deck. The four cross-street gateway bridges (`mh = 3.3` in OSM) stay open at ground level (~5.4 m arch crown) so all four residential cross-streets remain drivable.

```sh
python3 -I tools/massing_parts.py -360,1500,-100,1620 --min-h=8 --heights
```

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Mokotowska north corner (-355, 1501) | h 27.4 m (LoD2), 53 corners, 30 x 23 m, 531 m2 | Tall grey-roofed pre-war/corner block north of Plac Zbawiciela | not ours: separate corner tenement outside the Latawiec ring |
| Mokotowska / Natolińska link (-329, 1501) | h 20.8 m (LoD2), 14 corners, 59 x 13 m, 666 m2 | Grey flat-roofed residential block north of NW wing | not ours: separate street range behind the NW wing |
| West throat north link (-338, 1542) | h 17.5 m (LoD2), 9 corners, 25 x 13 m, 303 m2 | Lower 5-storey beige/grey flat-roof connector between Plac Zbawiciela and NW wing | not ours: lower transitional link outside the red-roofed Latawiec blocks |
| West throat south link (-342, 1589) | h 17.5 m (LoD2), 12 corners, 24 x 13 m, 300 m2 | Lower 5-storey beige/grey flat-roof connector between Plac Zbawiciela and SW wing | not ours: lower transitional link outside the red-roofed Latawiec blocks |
| NW bent wing (-306, 1542) | h 24.1 m (LoD2), 19 corners, 52 x 23 m, 639 m2 | Bent 6-storey brick-and-cream pavilion with tall west throat arcade and red-tile mansard roof | fixed: 20.8 m eave shell + 24.8 m red-tile mansard frustum and grey deck |
| NW gateway west pier (-285, 1527) | h 24.1 m (OSM tag only), 11 corners, 10 x 5 m, 48 m2 | Cream plaster west pier of the ul. Natolińska archway pavilion under red mansard roof | fixed: 20.8 m cream pier + continuous red mansard roof |
| NW gateway arch bridge (-279, 1528) | h 24.1 m (LoD2), mh 3.3 m, 6 corners, 10 x 7 m, 69 m2 | Monumental round-headed drive-through archway over ul. Natolińska with balustrade above | fixed: open round-headed barrel portal (no road collider) + upper cream block and red mansard |
| NW gateway east pier (-270, 1528) | h 24.1 m (LoD2), 17 corners, 20 x 13 m, 235 m2 | Cream plaster east half of the NW gateway pavilion joining the north long range | fixed: 20.8 m cream pier + continuous red mansard roof |
| North long central range (-200, 1533) | h 24.1 m (LoD2), 41 corners, 111 x 14 m, 1407 m2 | 111 m range with rusticated 2-storey cream base, 4 entrance porticoes, 3 brick-red upper floors and red mansard roof | fixed: simplified 20.8 m shell + 4 projecting porticoes + 24.8 m red mansard roof |
| NE gateway west pier (-131, 1534) | h 24.1 m (LoD2), 14 corners, 20 x 13 m, 226 m2 | Cream plaster west half of the ul. Służewska gateway pavilion (Wyzwolenia 8) | fixed: 20.8 m cream pier + continuous red mansard roof |
| NE gateway arch bridge (-121, 1535) | h 24.1 m (LoD2), mh 3.3 m, 6 corners, 10 x 9 m, 90 m2 | Monumental round-headed drive-through archway over ul. Służewska with balustrade above | fixed: open round-headed barrel portal (no road collider) + upper cream block and red mansard |
| NE gateway east pier (-114, 1536) | h 24.1 m (OSM tag only), 7 corners, 10 x 4 m, 36 m2 | Cream plaster east pier of the ul. Służewska archway pavilion | fixed: 20.8 m cream pier + continuous red mansard roof |
| NE bent wing (-97, 1545) | h 24.1 m (LoD2), 27 corners, 56 x 30 m, 760 m2 | Bent 6-storey brick-and-cream east-end pavilion (extends east of x = -100 to -77) under red mansard roof | fixed: included to complete the symmetrical Latawiec ring; 20.8 m eave + 24.8 m red mansard |
| SW bent wing (-307, 1596) | h 24.1 m (LoD2), 23 corners, 52 x 23 m, 637 m2 | Bent 6-storey brick-and-cream west-end pavilion mirroring NW wing with throat arcade and red mansard | fixed: 20.8 m eave shell + 24.8 m red-tile mansard frustum and grey deck |
| SW gateway west pier (-288, 1611) | h 24.1 m (LoD2), 7 corners, 11 x 5 m, 58 m2 | Cream plaster west pier of the ul. Sempołowskiej archway pavilion | fixed: 20.8 m cream pier + continuous red mansard roof |
| SW gateway arch bridge (-283, 1610) | h 24.1 m (LoD2), mh 3.3 m, 7 corners, 11 x 6 m, 61 m2 | Monumental round-headed drive-through archway over ul. Sempołowskiej with balustrade above | fixed: open round-headed barrel portal (no road collider) + upper cream block and red mansard |
| SW gateway east pier (-272, 1611) | h 24.1 m (LoD2), 15 corners, 13 x 21 m, 248 m2 | Cream plaster east half of the SW gateway pavilion | fixed: 20.8 m cream pier + continuous red mansard roof |
| South long central range (-202, 1611) | h 24.1 m (LoD2), 34 corners, 111 x 14 m, 1430 m2 | 111 m south boulevard range: 2-storey cream base, 2–3 brick-red upper floors, pale cream top storey and red mansard roof | fixed: simplified 20.8 m shell + 4 projecting porticoes + 24.8 m red mansard roof |
| SE gateway west pier (-135, 1618) | h 24.1 m (LoD2), 15 corners, 13 x 20 m, 235 m2 | Cream plaster west half of the ul. Czerwijowskiego gateway pavilion | fixed: 20.8 m cream pier + continuous red mansard roof |
| SE gateway arch bridge (-125, 1617) | h 24.1 m (LoD2), mh 3.3 m, 7 corners, 11 x 7 m, 71 m2 | Monumental round-headed drive-through archway over ul. Czerwijowskiego with balustrade above | fixed: open round-headed barrel portal (no road collider) + upper cream block and red mansard |
| SE gateway east pier (-119, 1618) | h 24.1 m (LoD2), 8 corners, 11 x 6 m, 60 m2 | Cream plaster east pier of the ul. Czerwijowskiego archway pavilion | fixed: 20.8 m cream pier + continuous red mansard roof |
| SE bent wing (-97, 1603) | h 24.1 m (LoD2), 18 corners, 52 x 24 m, 633 m2 | Bent 6-storey brick-and-cream east-end pavilion (extends east of x = -100 to -79) mirroring NE wing | fixed: included to complete the symmetrical Latawiec ring; 20.8 m eave + 24.8 m red mansard |

## 3. Facade, base to top

Every street-facing elevation of Osiedle Latawiec divides cleanly into three horizontal zones observed directly in Street View:
- **Base (0.0 to 7.2 m)**: 0.9 m warm ochre sandstone plinth (`#b5986f`) beneath a two-storey horizontally rusticated cream plaster zone (`#e6e0d2`, `kit_joints`), with tall ground-floor windows/shopfronts and shorter mezzanine windows topped by a projecting cream string course (`kit_ledge` at 7.1 m). On the four narrow throat faces (`nw_wing`, `sw_wing`, `ne_wing`, `se_wing` facing Al. Wyzwolenia), the ground floor opens as a 4-bay tall round-headed rusticated cream arcade (`kit_open_arcade`, 2.2 m deep, 5.8 m tall). On the four cross-street gateway pavilions (`nw_gate`, `ne_gate`, `sw_gate`, `se_gate`), the base opens into a monumental round-headed drive-through barrel arch (`kit_open_portal`) flanked by pedestrian openings and topped by a stone balustrade balcony (`kit_balcony_run` `Rail.SOLID`). On `n_long` and `s_long`, four projecting square-headed cream entrance porticoes break the 111 m base.
- **Brick-red upper shaft (7.2 to 17.6 m on north/wings; 7.2 to 15.2 m on south range)**: warm reddish-brown clinker brick (`#8f4536`, distinct brick-red by day and dusk) cut by continuous vertical cream window-surround strips (`kit_lesenes`) and horizontal cream floor ledges (`kit_ledge`), framing white-trimmed windows (`kit_panes` in `flats_warm` + `kit_flat`) with dark iron French balconette rail strips on floors 3–4. The four cross-street gateway pavilions stay full-height warm cream/buff plaster (`#e2d8c2`) with no brick band, matching `BFoMUD5IW_k86iPLlHYOCg_h000.jpg` and `_h180.jpg`.
- **Top storey & cornice (17.6 to 20.8 m)**: pale cream attic band / continuous eaves frieze with dark iron rail line on the bent wings and south range, capped by a projecting cream eaves cornice (`kit_ledge` at 20.4 m) and shade band (`kit_shade`).

Bay rhythms (`kit_rhythm`, left to right facing each front):
- `n_long` and `s_long` (111 m): `[1, 1, -0.7, 1, 1, 1, 1, 1, -0.7, 1, 1, 1, 1, 1, -0.7, 1, 1, 1, 1, 1, -0.7, 1, 1]` (20 window bays in four groups separated by the 4 entrance portico axes).
- Bent wings diagonal faces (~21 m): `[1, 1, 1, 1, 1, 1]` (6 even framed brick bays, matching `BFoMUD5IW_k86iPLlHYOCg_h090.jpg`).
- Bent wings throat faces (~15.5 m): `[1, 1, 1, 1]` (4 bays over the 4-bay tall round-headed cream arcade).
- Gateway pavilions (`nw_gate`, `ne_gate`, `sw_gate`, `se_gate`): `[1, 1, 1]` over the wide east/west solid pier + 1 central triple-width bay above the open archway + 1 bay over the narrow outer pier.

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| North long south face | Aleja Wyzwolenia boulevard | 0 | refs/mdm_wyzw/streetview/N7SNQpBtRFyglYRo-4B35g_h000.jpg, refs/mdm_wyzw/streetview/N7SNQpBtRFyglYRo-4B35g_h045.jpg, refs/mdm_wyzw/streetview/N7SNQpBtRFyglYRo-4B35g_h315.jpg | yes | Two-storey rusticated cream base with tall ground + mezzanine windows and 4 projecting entrance porticoes below 3 dark brick-red upper floors with white window surrounds and French balconettes |
| NE gateway and NE bent wing | Aleja Wyzwolenia east plaza and ul. Służewska | 0 | refs/mdm_wyzw/streetview/BFoMUD5IW_k86iPLlHYOCg_h000.jpg, refs/mdm_wyzw/streetview/BFoMUD5IW_k86iPLlHYOCg_h045.jpg, refs/mdm_wyzw/streetview/BFoMUD5IW_k86iPLlHYOCg_h090.jpg | yes | Full-height cream gateway with monumental round carriage arch (`Wyzwolenia 8` / `Służewska`), flanked pedestrian portals and stone balustrade; adjoining NE bent wing has 6 brick-red upper bays with white surrounds and cream top attic over rusticated cream base |
| South long and SE gateway / wing | Aleja Wyzwolenia boulevard (looking south) | 180 | refs/mdm_wyzw/streetview/BFoMUD5IW_k86iPLlHYOCg_h135.jpg, refs/mdm_wyzw/streetview/BFoMUD5IW_k86iPLlHYOCg_h180.jpg, refs/mdm_wyzw/streetview/BFoMUD5IW_k86iPLlHYOCg_h225.jpg | yes | Symmetrical south long block with cream base, brick-red middle floors, warm buff-cream top storey and red mansard roof with dormers; full-height cream SE gateway arch over ul. Czerwijowskiego; brick-and-cream SE bent wing |
| West throat arcades | Aleja Wyzwolenia west entrance (from Plac Zbawiciela) | 90 | refs/mdm_wyzw/streetview/CAoSFkNJSE0wb2dLRUlDQWdJRDRpclRlUnc._h180.jpg, refs/mdm_wyzw/streetview/CAoSFkNJSE0wb2dLRUlDQWdJRDRpclRlUnc._h225.jpg | yes | Tall round-headed horizontally rusticated cream plaster arcade piers on the north throat looking across to brick-red upper storeys with white window frames on the south throat |
| East throat exterior | Aleja Wyzwolenia east approach (from Plac Na Rozdrożu) | 270 | refs/mdm_wyzw/streetview/BFoMUD5IW_k86iPLlHYOCg_h090.jpg, refs/mdm_wyzw/streetview/BFoMUD5IW_k86iPLlHYOCg_h135.jpg | yes | Paired brick-and-cream eastern wings turning toward the east throat with red-tile mansard roofs and cream ground-floor arcades |
| North and south outer courtyard backs | Inner Piękna / Armii Ludowej residential courtyards | 180 | none (courtyard back faces have no Street View frame in refs/mdm_wyzw; 3D Tiles orbits h000/h180 confirm plain cream plaster grid) | no | Plain pale cream plaster with regular residential window rows (`MDM_COURT_GRID`), no brick cladding |

## 4. Roof

Continuous steep terracotta-red tiled mansard/hipped slopes (`#b04e39`) rising 4.0 m from the 20.8 m eaves cornice to a ~3.2 m inset pale grey zinc upper deck (`#9b9e9e` at 24.8 m) on all ten blocks, verified on `mdm_wyzw_top.png` and all eight 3D Tiles orbits. Pale cream gable/box dormers punctuate the steep red street-facing slopes along the long ranges and bent wings.

## 5. Colour and material

Three clearly separated daylight colours sampled from `BFoMUD5IW_k86iPLlHYOCg_h090.jpg`, `_h180.jpg` and `N7SNQpBtRFyglYRo-4B35g_h045.jpg`:

| Part | Colour | Material code |
| --- | --- | --- |
| Cream rusticated base & gateway pavilions | warm cream plaster `#e5dfd0` (plinth `#b5986f`, trim `#f0ebe0`) | `M_STONE` |
| Brick-red upper shaft (accent) | warm brick-red `#8f4536` | `M_STONE` |
| Window surrounds & string courses | crisp off-white `#f0ebe0` | `M_STONE` |
| Glazing & frames | blue-grey pane `#6e8599`, dark iron rail `#2e3235` | `M_PANE`, `M_STONE` |
| Roof slopes & upper deck | terracotta tile `#b04e39`, pale zinc deck `#9b9e9e` | `M_STONE` |
| Arcade & gateway night lighting | warm soffit glow `#c89c68`, warm-white pendant `#ffe2b7`, warm shop/vault glass `#e4c48a` | `M_LAMP`, `M_PAVILION` |
| Outer courtyard back walls | pale cream plaster `#dfd9cb` with 3.2 m shader window grid | `MDM_COURT_GRID` (`M_STONE + 0.125`) |

## 6. Ground

Built strictly on mapped OSM footprints over `terrain_height()`. Solid colliders (`_collide`) cover every ground-level pier and block footprint (with arcade throat walls inset 2.2 m behind the open arcade piers). The four cross-street gateway bridges (`idx=12155` ul. Natolińska, `idx=12152` ul. Służewska, `idx=12146` ul. Sempołowskiej, `idx=12149` ul. Czerwijowskiego) keep their ground passage completely open with **no collider** over the carriageway, while their flanking solid piers carry full colliders.

## 7. Night and hours

Night check: no night photo (refs/mdm_wyzw contains daylight Street View and 3D Tiles only; L2 site follows the adjacent MDM pass A residential + warm arcade lighting family), family default

Family: residential grid, screens and shop glass

Profile: flats_warm (residential apartments grouped by flat with `kit_flat(6.4)` on street faces and `MDM_COURT_GRID` on courtyard backs; ground-floor arcades and porticoes stay warm dusk to dawn)

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | Four throat round-headed arcades (`nw_wing`, `sw_wing`, `ne_wing`, `se_wing`) recessed ground shops and 8 central entrance portico glazed doors | warm amber-gold `#e4c48a` | dusk to dawn | `kit_open_arcade(..., warm_night=true)` and `kit_lobby` (`M_PAVILION`) |
| edges | Soffits and hanging pendants inside the 4 throat arcades, 4 drive-through cross-street archways and 8 entrance porticoes | warm amber soffit `#c89c68` + warm-white lantern `#ffe2b7` | dusk to dawn | `_mdm_arcade_fixture` (`M_LAMP`) |
| stairwells | Ground-floor and mezzanine stairwell bays at the 8 projecting porticoes on `n_long` and `s_long` | warm pale residential glow | dusk to dawn | `kit_panes` (`M_PANE`, `retail_podium` on base, `flats_warm` above) |

By day and in rain: Low dusk sun catches the warm brick-red upper storeys and terracotta mansard roofs along Aleja Wyzwolenia while the crisp white window surrounds and cream rusticated bases separate cleanly from the brick; after dark, the warm amber glow of the throat arcades, drive-through archways and entrance porticoes reflects along the wet boulevard beneath sparse apartment windows.

## 8. Detail level and budget

L2 triangle budget 3000 (never raised to pass). One merged surface in the shared building material, zero extra draw calls, zero new shaders or materials.

```sh
python3 -I tools/facade_budget.py open_arcade:4:4 open_portal:4 balcony_run:4 lesenes:10:9 panes:480 joints:10:4 shade:20 --base=820 --budget=3000
```

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| shells | simplified polygon prisms split into cream base, brick shaft and cream top band | 20.8 m eave height across 10 ranges | mapped OSM footprints (`x = -326..-77, z = 1519..1624`) | `M_STONE`, `MDM_COURT_GRID` | brick-red upper storeys over cream base, plain cream court backs |
| mansard_roofs | pitched frustum skirts with 3.2 m inset flat ridge decks and lean dormers | 20.8 to 24.8 m | all 10 Latawiec blocks | `M_STONE` | red-tile mansard roofs with grey zinc top cap and dormers |
| throat_arcades | 4-bay deep 3D round-headed open arcades (`kit_open_arcade`) with `M_LAMP` pendants | 15.5 m wide × 5.8 m tall × 2.2 m deep | west (`nw_wing`, `sw_wing`) and east (`ne_wing`, `se_wing`) throats | `M_STONE`, `M_PAVILION`, `M_LAMP` | tall cream arcaded ground floor glowing warm at night |
| drive_archways | 4 open round-headed barrel portals (`kit_open_portal`) + `kit_balcony_run` `SOLID` + `M_LAMP` soffit | ~6–8 m span × 5.4 m crown | Natolińska, Służewska, Sempołowskiej, Czerwijowskiego crossings | `M_STONE`, `M_LAMP` | drivable monumental cross-street archways with balustrades |
| porticoes | 8 shallow projecting cream entrance portals with warm `kit_lobby` glass and `M_LAMP` lantern | 3.6 m wide × 5.6 m tall × 0.8 m deep | 4 per long central range (`n_long`, `s_long`) | `M_STONE`, `M_PAVILION`, `M_LAMP` | residential boulevard entrances glowing warm at night |
| brick_facade_grid | vertical cream surround `kit_lesenes`, horizontal `kit_ledge` string courses, `kit_panes` windows and iron French balconette bars | 3 upper storeys across street fronts | all boulevard-facing brick and cream facades | `M_STONE`, `M_PANE` | crisp white-framed window rhythm on brick-red walls with `flats_warm` night lights |
