# Wiejska and around: Kancelaria Senatu, Wolf Nullo, Kamienica Karskich, Kamienica Lindelfelda

Four sites in `game/scripts/landmarks/ujazdow.gd`: `kancelaria_senatu`, `wolf_nullo`,
`karskich`, `lindelfelda` (`_find_<key>`, `_build_<key>`). Modelling queue v2 row 30 (F,
2026-11-27: buildings with no model first), Gemini lane. Today all four are the map's plain prisms.
First row built with the new window rules (F, 2026-11-28 15:38: "new ones with the newer skills").

Sources: Google Photorealistic 3D Tiles via Cesium ion, 2026-11-28 (`refs/<slug>/3dtiles/` for
slugs kancelaria_senatu, wolf_nullo, kamienica_karskich, kamienica_lindelfelda: eight orbits at
pitch -30, four faces at pitch -10 and the top); Google Street View, 2026-11-28
(`refs/<slug>/streetview/`); Mapillary (`refs/<slug>/street/`, kancelaria_senatu and
kamienica_karskich only). Reference only, gitignored, never copied. OpenStreetMap landmarks found
by name: "Kancelaria Senatu" (34 nodes, about 38 x 38 m, centre about (168.9, 827.6)),
"Wolf Nullo" (35 nodes, 20 x 42 m, about (256.8, 713.3)), "Kamienica Karskich" (9 nodes,
35 x 41 m, about (15.3, 772.4)), "Kamienica Jakuba Lindelfelda" (31 nodes, 57 x 45 m, about
(20.1, 877.0)). The building is at the centre of each orbit view; the 3D Tiles views are the
authority for massing, heights and roof colours.

## Identity

1. **Kancelaria Senatu**: a 1930s office block in pale cream stone render #e4dcc8, six storeys
   with a rusticated light stone ground floor, string courses, a corner pavilion with a grey
   hipped metal roof #7a7e80 and a flat grey roof over the wings; tall upright windows in a strict
   rhythm, an arched stone entrance with a glazed wooden door.
2. **Wolf Nullo**: a new five-storey apartment villa by the Ujazdów park, in pale travertine
   cladding #d9d2c2 with tall narrow windows in deep reveals, dark bronze #3a3530 window frames,
   one dark-framed glazed bay rising up a corner, a set-back top storey and a flat roof; a low
   hedge and fence round it.
3. **Kamienica Karskich**: a white-grey neo-renaissance corner tenement #ecebe6, five storeys plus
   a mansard, rich window surrounds with segmental and triangular hoods on the first floor, iron
   balconies on consoles over the entrance and the corner, a rusticated ground floor with round
   arched windows and an arched gate, a strong cornice; grey roof #6e7378.
4. **Kamienica Lindelfelda**: a long cream eclectic tenement #e8dcc0 on a busy street front, five
   storeys, many small iron balconies, window hoods and pilasters on the upper floors, a darker
   plinth #b8ad98 with shop fronts and an arched gate, a cornice, a grey roof with skylights round
   inner courtyards.

## Massing

Each from its own outline; ground = `_ground_under`; simplify only short wiggles; work out the
street fronts from the outlines and the 3D top views (print each once).
- kancelaria_senatu: ground floor 0-4.2 m (rusticated), three main storeys to 14.4 m, cornice/4th storey to 17.5 m, set-back/attic 5th storey to 21.0 m (LoD2 roof level 21 m), grey-green hipped/pitched metal perimeter roofs to 22.8 m and central roof pavilion/plant to 24.5 m (LoD2 roof level 22 m).
- wolf_nullo: 0-3.4 m ground floor + four 1-storey west garden boxes (LoD2 roof level 4 m), three upper travertine storeys to 14.8 m (LoD2 roof level 16 m at parapet), cantilevered dark-bronze east glazed bay 2.6-12.5 m (LoD2 roof levels 12-13 m), set-back 5th-storey roof penthouse to 17.8 m (LoD2 roof level 18 m).
- karskich: ground floor 0-4.8 m (rusticated arched windows and central gate), four upper storeys to 19.6 m (LoD2 roof level 20 m), strong cornice, silver-grey pitched mansard with dormers to 23.6 m (LoD2 roof level 23 m); open central courtyard with low 10 m inner west annex (LoD2 roof level 10 m) and taller back firewall/wing to 24.5 m (LoD2 roof level 25 m).
- lindelfelda: ground floor 0-4.5 m (darker plinth with shop fronts and central arched gate), four upper storeys to 19.5 m, cornice, dark grey pitched roof to 23.5 m on the west Al. Ujazdowskie wing and 22.5 m on the courtyard wings (LoD2 roof levels 23 m and 25 m); two open inner courtyards to the sky inside the outline.

**Kancelaria Senatu**

3D check: refs/kancelaria_senatu/3dtiles/kancelaria_senatu_top.png 2026-11-28, with orbits h045, h090 and face180.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Kancelaria Senatu at 169, 828 | h 17.5 m (LoD2), 34 corners, 36 x 37 m, 792 m2; roof level 21 m (350 m2 round 163, 831) and 22 m (367 m2 round 166, 831) | L-plan cream stone block with chamfered SW corner, 4 main storeys to ~17.5 m plus attic storey to 21.0 m, grey-green hipped perimeter roofs to ~22.8 m and central roof pavilion/plant to ~24.5 m | fixed: stepped attic at 21.0 m with grey-green hipped perimeter roofs and central roof pavilion matching 3D top and orbits |
| part at 166, 809 | h 4.3 m (LoD2), 6 corners, 15 x 4 m, 64 m2; roof level 5 m (60 m2 round 168, 810) | low one-storey garage annex standing ~2 m outside the north end of Kancelaria Senatu | not ours: separate low garage outside the Kancelaria Senatu outline (kept by the map, zone stays clear) |

**Wolf Nullo**

3D check: refs/wolf_nullo/3dtiles/wolf_nullo_top.png 2026-11-28, with orbits h045, h135, h225 and face000/090/180/270.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Wolf Nullo at 257, 713 | h 14.2 m (LoD2), 35 corners, 42 x 17 m, 548 m2; roof levels 4 m (56 m2 round 252, 714), 12 m (35 m2 round 263, 725), 13 m (78 m2 round 264, 718), 16 m (318 m2 round 259, 718), 18 m (44 m2 round 258, 722) | narrow N-S travertine 4-storey slab to ~15.0 m with west ribbon balconies, four 1-storey west garden boxes (4 m), cantilevered dark-bronze glazed bay on SE/east flank (12-13 m) and set-back rooftop penthouse spine to ~17.8 m | fixed: built four 1-storey west boxes, main 4-storey travertine slab, dark-bronze east bay/wing and set-back penthouse to match all five LoD2 levels and 3D views |

**Kamienica Karskich**

3D check: refs/kamienica_karskich/3dtiles/kamienica_karskich_top.png 2026-11-28, with orbits h045, h225 and face090/180.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Kamienica Karskich at 15, 772 | h 20.8 m (LoD2), 9 corners, 36 x 31 m, 889 m2; roof levels 10 m (208 m2 round 12, 773), 20 m (185 m2 round 26, 764), 23 m (294 m2 round 20, 767), 25 m (181 m2 round 13, 776) | 5-storey white-grey neo-renaissance Wiejska 19 tenement (eave ~19.6 m) with bright silver-grey pitched mansard and 11 dormers (ridge ~23.6 m), open central courtyard with low ~10 m inner annex and higher ~24.5 m west back wing/firewall | fixed: cut open central courtyard with 10 m inner west deck, silver-grey pitched roof with dormers on Wiejska wing and raised west wing to match 3D top and LoD2 levels |

**Kamienica Jakuba Lindelfelda**

3D check: refs/kamienica_lindelfelda/3dtiles/kamienica_lindelfelda_top.png 2026-11-28, with orbits h045, h090 and face000/090.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Kamienica Jakuba Lindelfelda at 20, 877 | h 20.8 m (LoD2), 31 corners, 55 x 31 m, 1500 m2; roof levels 23 m (361 m2 round 23, 877) and 25 m (814 m2 round 5, 881) | 5-storey cream eclectic tenement facing Al. Ujazdowskie (west, 11 bays, eave ~19.5 m, dark grey pitched roof to ~23.5 m), deep courtyard wings round two open courtyards (roof to ~22.5 m) and exposed weathered plaster/brick south party wall | fixed: cut two open inner courtyards with dressed courtyard walls, dark grey pitched roofs (23.5 m west, 22.5 m wings) and brick-patched south party wall matching 3D top and face000 |
| part at 36, 894 | h 17.5 m (OSM tag only), 7 corners, 17 x 11 m, 158 m2; roof level 0 m (1 m2 round 28, 892) | separate 5-storey pale beige building standing south-east of Lindelfelda's courtyard wing | not ours: separate neighbouring building outside Lindelfelda's outline (kept by the map, zone stays clear) |

## Facade

Kit parts only, by the recipe in docs/design/facade-kit.md section 9 (2026-11-28): kit_casement /
kit_casements for street and side windows (frame colour and glazing bars), kit_panes only on
courtyard and back faces, kit_rhythm for each street front's bay rhythm, kit_door and
kit_shop_bay on the ground floor, kit_balcony_run (iron-like rails on the tenements, glass on Wolf
Nullo) and kit_loggia, kit_shade under cornices, balcony bands and over ground-floor glass,
kit_ledge for string courses and the darker plinth band, kit_cornice_ring, kit_pilaster,
kit_dormer, kit_bands for rustication, kit_flat(6.0) on the three housing buildings, kit_front_out
and kit_ccw. No signs, plaques, flags, logos or shop names.

Bay rhythm: counted from Street View and the 3D face views at build time and written into the
As built note as a kit_rhythm list per street front. Three colours per building (wall, accent,
frame) kept apart; glass varies per window between three or four close tones by a stable hash of
bay and floor; wall colours banded slightly per floor band.

## Roof

Kancelaria: flat grey #8a8d90 with a parapet, the corner pavilion's grey hipped metal roof #7a7e80.
Wolf Nullo: flat grey with the set-back top storey and a low parapet. Karskich: grey mansard
#6e7378 with dormers. Lindelfelda: grey pitched roof #6e7378 with a few skylights.

## Colour and material

As listed under Identity. All M_STONE (glass by the kit). No new material, light or node: one
site mesh each. No signs, shop names, logos or flags.

## Ground and night

Collision follows each outline. At night the shop fronts on Lindelfelda and the lobby of Wolf Nullo
glow softly (M_PAVILION where the kit allows); the rest stays dark.

## Detail level and budget

L3 for all four (street-front buildings close to the Sejm route), triangle budget 5500 at most. Budgets in both
game/tools/check_mesh_quality.gd BUDGET and game/tools/check_sites.gd BUDGET:
`"kancelaria_senatu": 4500`, `"wolf_nullo": 3000`, `"karskich": 4500`, `"lindelfelda": 5500`.

## Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| ks_block | six-storey cream stone office, string courses, framed windows | 0-21.0 m | Kancelaria outline | M_STONE #e4dcc8 | 1 |
| ks_pavilion | corner pavilion with a grey hipped roof | 21.0-25.0 m | Kancelaria corner | M_STONE #7a7e80 | 1 |
| wn_villa | travertine villa, deep-reveal tall windows, glazed corner bay | 0-16.8 m | Wolf Nullo outline | M_STONE #d9d2c2 / #3a3530 | 2 |
| kk_front | white-grey corner tenement, hoods, iron balconies, arched ground floor | 0-19.6 m | Karskich street faces | M_STONE #ecebe6 | 3 |
| kk_mansard | grey mansard with dormers | 19.6-23.6 m | Karskich roof | M_STONE #6e7378 | 3 |
| kl_front | long cream tenement, balconies, pilasters, shop fronts, gate | 0-18.5 m | Lindelfelda street face | M_STONE #e8dcc0 / #b8ad98 | 4 |
| kl_roof | grey roof round the courtyards | 18.5-21.5 m | Lindelfelda roof | M_STONE #6e7378 | 4 |
| collision | outlines | full height | each outline | (collider) | 1 |

## As built, 2026-11-28

Built in `game/scripts/landmarks/ujazdow.gd` using the facade kit lean parts (`kit_casement`, `kit_rhythm`, `kit_balcony_run`, `kit_shade`, `kit_flat(6.0)` on housing, `kit_front_out`, `kit_ccw`). Massing and roof heights were matched to the 3D Tiles top/orbit views and LoD2 roof levels:
- **kancelaria_senatu**: 4 main storeys to cornice 17.5 m + set-back 5th attic storey to 21.0 m, grey-green hipped perimeter roofs (#6c7876) to 23.0 m, SW corner pavilion hipped roof to 24.6 m, and inner roof plant box. Colours: wall `#e4dcc8` (base `#d4cab4`, plinth `#7c7870`), accent/trim `#c6baa0` & roof `#6c7876`, frame `#f4f2ec`. Rhythms: NW Frascati `[1, 1, 1, 1, 1, 1.35, 1, 1]` (8 bays, bay 5 arched timber entrance + canopy), SW corner `[1.1, 1, 1, 1, 1.1]` (5 bays, giant pilasters + attic balustrade), South `[1, 1, 1.25, 1, 1, 1, 1, 1]` (8 bays), North `[-0.35, 1, 1, 1, -0.35]` (3 bays). Replaces photo front `b7864`.
- **wolf_nullo**: 4-storey travertine slab to 15.2 m (matching LoD2 16 m), four 1-storey west garden boxes to 3.0 m (LoD2 4 m), cantilevered dark-bronze glazed corner bay 2.6-12.6 m + east bronze flank wing to 13.0 m (LoD2 12-13 m), set-back 5th-storey penthouse spine to 17.8 m (LoD2 18 m), low south green hedge & fence. Colours: wall `#d9d2c2`, accent `#4c4640`, frame `#2c2824`. Rhythms: South `[1, 1, 1, 1, 1]` (5 narrow bays, asymmetric ground/top blind panels as in Street View), West `[1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1]` (11 bays, 3 continuous glass balcony runs), East bronze wing `[1, 1, 1, 1, 1]` (5 bays) + NE `[1, 1, 1]` (3 bays), North `[1, 1, 1, 1]` (4 bays).
- **karskich**: Wiejska 19 tenement (0-19.6 m eave, silver-grey mansard `#98a0a6` with 9 dormers to 23.6 m, open central courtyard with 10 m inner annex and 24.4 m west back wing matching LoD2 10/20/23/25 m). Colours: wall `#ecebe6` (base `#dad7cf`, plinth `#8e8c86`), accent `#2a2c2f` iron / `#c2beb4` hoods / `#98a0a6` roof, frame `#f7f7f4`. Rhythm: Wiejska `[1.2, 1, 1, 1, 1, 1.25, 1, 1, 1, 1, 1.2]` (11 bays, central arched gate + 10 arched ground windows, symmetrical balconies on 1st-3rd floors; no flags). Replaces photo front `b1436`.
- **lindelfelda**: Al. Ujazdowskie 22 long tenement (0-19.5 m eave, dark grey pitched roof `#5c6166` to 23.5 m west / 22.5 m wings with 5 dormers and 3 skylights, two open inner courtyards, exposed brick-patched south party wall matching LoD2 23/25 m and 3D Tiles). Colours: wall `#e8dcc0`, accent plinth `#b8ad98` / iron `#2a2c2f` / roof `#5c6166`, frame `#f5f2ea`. Rhythms: Al. Ujazdowskie `[1.3, 1, 1, 1, 1, 1.35, 1, 1, 1, 1, 1.3]` (11 bays, central arched gate + 10 glowing shop bays, full-width 1st-floor iron balcony + paired & stacked upper balconies), South party wall `[1, 1, 1]` (3 west stacks + brick firewall). Street block `2070907` skipped in `fronts.gd` `LM_BLOCKS`.
