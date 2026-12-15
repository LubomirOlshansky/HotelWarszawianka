# Kościół Świętego Krzyża (Holy Cross): spec (v2)

Site key `sw_krzyz` in `game/scripts/landmarks/churches.gd` (`_build_krzyz`, `_krzyz_tower`,
`_krzyz_helm`, `_krzyz_roof`). Rebuilt 2026-12-14 as one whole L3 church model replacing the
LoD2 mass (`SKINS` `"model": true` in `game/scripts/landmarks/shared.gd`), from Google 3D Tiles
(`refs/swkrzyz13/3dtiles/`, `refs/kp_f/3dtiles/`) and Google Street View
(`refs/swkrzyz13/streetview/`). In the 3D Tiles the east facade is wrapped in renovation
scaffolding, so facade architecture is taken from Street View while the tower helms, cruciform
roof, side walls and plan come from the 3D Tiles and GUGiK LoD2 heights.

## 1. Identity

Józef Szymon Bellotti's baroque church (1679-1696, rebuilt after 1944) on the west side of
Krakowskie Przedmieście opposite the University of Warsaw's gate, where Chopin's heart rests.

1. **Two massive square towers** flanking the 40 m east front, rising through three stages to
   cornices at 33.5 m and crowned by **fat, bright verdigris-green baroque copper helms**
   (sloping green skirt, chamfered arched copper lantern, overhanging cornice, bulbous ogee bell
   with four round oculi, upper collar and smaller bell, tapered spire, gilt ball and cross to
   57.5 m) — the church's unmistakable skyline feature.
2. **A wide, steep cruciform copper roof** in bright verdigris green (`#6fa892` in sun): a
   two-pitch nave-and-aisles roof behind the front, hipped north and south transept arms meeting
   at a crisp 29 m crossing ridge (no dome between the towers, no ridge turret), and a hipped
   west choir arm.
3. **A two-storey cream-white baroque east facade** between the towers with paired giant
   pilasters, a central twin-column portal under a pediment, flanking arched statue niches, a
   tall round-arched upper central window, pedimented tower windows, and a triangular pediment
   with a stepped baroque attic and gilt cross.
4. **The street-level terrace and "Sursum Corda"**: a wide pale-stone retaining wall and
   balustrade with flanking side stairs, centred on the black rusticated arched lower-church
   portal (`SVRSUM CORDA`, oak double door) carrying the bronze statue of Christ bearing the
   cross.

## 2. Massing

Plan frame (`kit_front`): origin `(-456.0, -510.1)` at the south-east corner of the south tower,
u axis `(-0.280, -0.960)` running NNW along Krakowskie Przedmieście for 39.8 m (church mirror
axis `u = 19.9`), +v axis `(0.960, -0.280)` pointing ENE into the street. Ground `_g` is the
terrain height at the front axis (`~11.3 m`); all foundations extend to `_g - 2.2 m` so no
corner floats over the 1.7 m site slope.

3D check: refs/swkrzyz13/3dtiles/swkrzyz13_top.png 2026-12-14, with all eight `-25` orbit views
(`swkrzyz13_h000..h315.png`), four face views (`swkrzyz13_face074..344.png`), and `kp_f` wider
context views.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| South tower | OSM `u 0..9.0, v -9.0..0`, LoD2 cornice 33.5 m, tip 57.5 m | square 3-stage tower, wide green skirt, copper lantern, fat ogee bell, small bell, spire and cross | fixed: rebuilt to true 9.0 x 9.0 m plan and 57.5 m fat verdigris helm |
| North tower | OSM `u 30.8..39.8, v -9.0..0`, LoD2 cornice 33.5 m, tip 56 m | exact twin of south tower abutting UW Philosophy wing at `u 39.8` | fixed: moved from old `u 26.9` to true `u 35.3` centre, matching LoD2 |
| Central east facade | OSM `u 9.0..30.8, v -1.2`, LoD2 attic 28-29 m | recessed 1.2 m between towers, 2 storeys to 22.5 m, pediment and stepped gable to 28.5 m, no dome | fixed: widened from 13.5 m to true 21.8 m span; no stray dome |
| Main nave and aisles | OSM `u 5.9..33.8, v -9.0..-27.5`, LoD2 eaves 20.5 m, break 23 m, ridge 29 m | broad cream hall with two-pitch verdigris roof (steeper nave, shallower aisle skirts) running to back of facade | fixed: replaces kept LoD2 skin with whole modelled nave and two-pitch copper roof |
| South and north transepts | OSM `u 2.0..37.6, v -27.5..-42.0`, LoD2 eaves 23 m, ridge 29 m | projecting arms at `u 2.0` and `u 37.6`, cream plaster with tall arched windows, hipped verdigris roofs meeting at crossing | fixed: replaces kept LoD2 skin with modelled transept arms and hipped crossing |
| Choir (west arm) | OSM `u 12.6..27.2, v -42.0..-63.8`, LoD2 eaves 23.5 m, ridge 29 m | tall cream presbytery continuing west from crossing, blind west end, hipped verdigris roof | fixed: replaces kept LoD2 skin with modelled choir and hipped copper roof |
| SW chapel and sacristy | OSM `u 6.3..12.6, v -42.0..-63.5`, LoD2 11..15 m | lower cream annex along south choir flank plus semi-octagonal SW chapel under weathered dark-copper ribbed dome | fixed: added as lower annex and polygonal domed chapel matching h045 |
| NW sacristy annexes | OSM `u 27.2..37.5, v -42.0..-63.5`, LoD2 14..22 m | stepped 3-part cream wing north of choir: 14 m east link, 19-22 m gabled mid block, 14-16 m west wing | fixed: added stepped NW annex volumes with green-grey roofs matching h090/h135 |
| Street terrace and Sursum Corda | in front of outline `u 1.2..38.6, v 0..4.8`, terrace 2.2 m, balustrade 3.2 m, statue 6.6 m | wide stone retaining terrace, flanking side stairs near towers, central black rusticated portal with bronze Christ on top | fixed: moved Sursum Corda to exact centre axis `u 19.9` over the black lower-church portal |
| Dom zakonny Księży Misjonarzy | mapped at `-519, -547`, h 14-16 m (LoD2) | 3-storey cream monastery wing with dormer green-grey roof abutting NW corner | not ours: separate mapped building kept in the city's LoD2 |
| Wydział Filozofii UW | mapped at `-495, -565`, h 15-16 m (LoD2) | 3-storey cream building with grey roof abutting north tower along `u 39.8` | not ours: separate mapped university building kept in the city's LoD2 |
| Instytut Filologii Klasycznej UW | mapped at `-460, -493`, h 14-16 m (LoD2) | 3-storey tenement with dormer roof south of church across 2.6 m gap | not ours: separate mapped building kept in the city's LoD2 |
| South link building | mapped at `-467, -508`, h 4.3 m (LoD2) | low 1-storey link tucked behind south tower at `u -2.6..6.6, v -14.8..-8.6` | not ours: separate mapped low link kept in the city's LoD2 |

## 3. Facade, base to top

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| east | Krakowskie Przedmieście | 90 | refs/swkrzyz13/streetview/CAoSF0NJSE0wb2dLRUlDQWdJRDh6WkNudmdF_h311.jpg, refs/swkrzyz13/streetview/4i9dA6_lwkZCXX1I38UB3g_h240.jpg, refs/swkrzyz13/streetview/4i9dA6_lwkZCXX1I38UB3g_h270.jpg, refs/swkrzyz13/streetview/4i9dA6_lwkZCXX1I38UB3g_h300.jpg | yes | wide stone terrace with balustrade and side stairs; central black rusticated SVRSUM CORDA arched portal with oak door and bronze Christ carrying cross; two-storey cream baroque front with paired giant pilasters, central twin-column portal, flanking arched statue niches, large arched upper window, pedimented tower windows, triangular pediment and stepped attic with cross; twin 3-stage belfry towers with fat green bell helms |
| south | south garden and Bartoszewicza | 0 | none (trees and enclosed garden block Street View along the south flank; openings read from 3D Tiles face344 and h315) | no | south tower flank with corner pilasters and arched upper/belfry openings; cream nave wall with two tall arched windows and pilasters; projecting south transept with central tall arched window; choir flank with two arched clerestory windows over lower chapel and polygonal dome |
| north | Missionaries' courtyard | 180 | none (closed monastery courtyard has no public Street View; openings read from 3D Tiles face164 and h180) | no | north tower flank; cream nave wall with two arched windows and pilasters; north transept with central arched window; choir clerestory window above stepped NW sacristy annexes with small casements |
| west | rear lane off Traugutta | 270 | none (rear service lane screened by trees has no clear Street View; massing read from 3D Tiles face074 and h090) | no | blind cream west end of choir with recessed panel and corner pilasters under hipped green roof; stepped NW sacristy with two rows of small casements; low SW polygonal chapel with ribbed dark dome |

- **Terrace and ground (`y 0..3.2 m`, `v 0..4.8 m`)**: warm pale-stone retaining wall (`y 0..2.2 m`)
  with horizontal rusticated wings (`kit_bands`), stone balustrade (`kit_attic BALUSTRADE`) with
  piers running across the front, flanking side flights of stairs climbing from `v 4.8` at both
  ends near the towers onto the upper terrace (`y 2.2 m`). Centred at `u 19.9`: the black
  rusticated arched portal (`y 0..3.6 m`, `w 3.2 m`), arched oak double door (`kit_door`), gold
  `SVRSUM CORDA` inscription (`kit_letters`), and the bronze Christ carrying the diagonal cross
  (`y 3.6..6.8 m`) on top.
- **Central east facade (`u 9.0..30.8`, `v -1.2`)**: `kit_rhythm` of 3 main bays `[2, 3, 2]`
  between paired giant pilasters (`kit_pilaster`):
  - Lower storey (`y 2.2..11.6 m`): central twin Corinthian column portal (`kit_column CORINTHIAN`,
    entablature, pediment, oak doors, dark inscription tablet); flanking bays each hold an arched
    statue niche with a pale stone statue and an upper rectangular relief panel; entablature band
    and cornice (`kit_ledge`) at `y 11.2..12.2 m`.
  - Upper storey (`y 12.2..21.8 m`): paired giant pilasters; large central round-arched window
    (`kit_tenement_window Head.ARCH_HOOD`, dark glass, `Bars.GRID`); flanking bays with tall
    hooded/arched windows; heavy continuous main cornice (`kit_cornice`) at `y 21.8..22.8 m`.
  - Crown (`y 22.8..30.6 m`): triangular pediment (`kit_pediment`) over the central bay, stepped
    baroque attic with side volute/pinnacle piers behind it, and a gilt cross to `30.6 m`.
- **Twin towers (`u 4.5` and `u 35.3`, `9.0 x 9.0 m`)**:
  - Stage 1 (`y 2.2..11.6 m`): corner paired pilasters, central pedimented rectangular window
    (`kit_tenement_window Head.GABLE`, dark frame, `Bars.GRID`) on the east face, matching
    entablature at `11.2..12.2 m`.
  - Stage 2 (`y 12.2..22.2 m`): corner paired pilasters, tall arched window (`Head.ARCH_HOOD`) on
    east and outer faces, heavy continuous cornice at `21.8..23.0 m`.
  - Stage 3 belfry (`y 23.0..33.5 m`, `8.2 x 8.2 m`): corner paired pilasters, large tall arched
    belfry openings on all four sides (`kit_round_window` / `Head.ARCH_HOOD` with dark louver
    glass), bold projecting cornice (`kit_cornice_ring`) at `32.6..33.6 m`.
- **Side walls and annexes**: cream plaster with buttress pilasters (`kit_pilaster`), dark-framed
  tall arched windows (`kit_tenement_window Head.ARCH_HOOD`, `Bars.GRID`) matching the exact bay
  counts on `face344` and `face164` (2 on each nave flank, 1 tall arched window on each transept
  end, 2 on the south choir flank, 1 on the north choir flank). NW sacristy annexes carry two
  rows of small dark-framed casements (`kit_casement`, `Bars.CROSS`).

## 4. Roof

Read from `refs/swkrzyz13/3dtiles/swkrzyz13_top.png` and orbit views `h045..h315`:

- **Cruciform church roof**: bright verdigris green copper (`#6fa892` main slopes, `#5e9580`
  shaded facets). Continuous east-west ridge at `y 29.0 m` from back of east facade (`v -1.5`)
  to west hip apex (`v -56.0`), intersected at `(u 19.9, v -35.0)` by the north-south transept
  ridge (`u 8.2..31.6`, `y 29.0 m`). The nave (`v -1.5..-27.5`) has a two-pitch slope: steep
  upper nave (`u 12.6..27.2`, eaves `23.2 m` to ridge `29.0 m`) transitioning into shallower aisle
  skirts (`u 5.9..12.6` and `u 27.2..33.8`, eaves `20.5 m` to `23.2 m`). Both transept arms
  (`u 2.0` and `u 37.6`) and the west choir end (`v -63.8`) are cleanly hipped down to `23.0-23.5 m`
  eaves. No dome over the crossing, no ridge turret.
- **Tower helms (`y 33.5..57.5 m`, identical on both towers)**:
  1. Wide square green copper base skirt (`8.4 x 8.4 m` at `y 33.5 m` tapering smoothly to
     `5.4 x 5.4 m` at `y 35.8 m`) covering the full tower top.
  2. Chamfered-square green copper lantern stage (`5.2 x 5.2 m`, `y 35.8..41.5 m`) with corner
     pilaster ribs and dark arched openings on all four sides.
  3. Overhanging green copper bell cornice (`6.4 x 6.4 m`, `y 41.5..42.3 m`).
  4. **Fat ogee bell cupola** (`y 42.3..47.8 m`): octagonal/chamfered convex swell reaching
     `r 3.45 m` (`6.9 m` wide — nearly as wide as the tower!) with four dark framed round oculi
     on the cardinal faces (`y 44.2 m`), curving gracefully inward to `r 1.25 m` at `y 47.8 m`.
  5. Upper neck collar (`y 47.8..48.8 m`) and **smaller upper bell bulb** (`y 48.8..51.8 m`,
     swelling to `r 1.75 m` then tapering to `r 0.45 m`).
  6. Tapered green copper finial spire (`y 51.8..54.5 m`), gilt ball (`y 54.5..55.2 m`), and
     tall gilt cross (`y 55.2..57.8 m`).
- **Annex roofs**: NW sacristy middle block under a green copper gable (`y 19..22 m`), west and
  east NW links under muted green-grey copper lean-to/hip roofs (`y 14..16 m`), SW chapel under a
  weathered dark-grey-green octagonal ribbed dome (`y 12..15.5 m`).

## 5. Colour and material

Three clearly separated roles (all in the shared city building surface, zero extra draw calls):

| Role / Part | Hex / Palette | Material code | Source |
| --- | --- | --- | --- |
| Wall plaster (nave, towers, facade) | `#ebe4d2` (`KRZYZ_WALL`) | `M_STONE` (floodlit) | Street View `4i9dA6_h240/300` warm cream-white |
| Accent 1: pilasters, trim, cornices | `#f3eee0` / `#dfd2b4` (`KRZYZ_TRIM`, `KRZYZ_PILASTER`) | `M_STONE` (floodlit) | `4i9dA6_h240` pale cream pilasters and bright cornices |
| Accent 2: copper roofs and tower helms | `#6fa892` (`KRZYZ_COPPER`) / `#5d9680` (`KRZYZ_COPPER_DARK`) | `M_STONE` | 3D Tiles `top`, `h315`, `h270` bright verdigris green |
| Terrace, plinths, balustrade | `#cfc5b0` (`PAL_CREAM_STONE.darkened(0.08)`) | `M_STONE` (floodlit) | `4i9dA6_h240/270` pale sandstone terrace |
| Black lower-church portal | `#232528` (`KRZYZ_BLACK`) | `M_STONE` | `4i9dA6_h270` black rusticated marble surround |
| Window frames and dark louvers | `#2a2c2f` (`PAL_IRON`) / `#2d353b` (`PAL_GLASS_DARK`) | `M_STONE` / `M_PANE` | `4i9dA6_h240`, `CAoSF0..._h311` dark glazing & bars |
| Oak church doors | `#9a6c3e` (`KRZYZ_OAK`) | `M_STONE` | `4i9dA6_h270` warm golden-oak panelled doors |
| Bronze statue (Christ & cross) | `#444743` (`PAL_BRONZE`) | `M_STONE` | `4i9dA6_h270/300` dark patinated bronze |
| Gilt crosses, balls, `SVRSUM CORDA` | `#c9a24a` (`PAL_GOLD`) | `M_STONE` | `4i9dA6_h270`, `CAoSF0..._h311` |

## 6. Ground

The raised stone terrace (`u 1.2..38.6, v 0..4.8 m`, height `2.2 m`) stands directly on the
Krakowskie Przedmieście pavement, with side stair flights on the north and south ends, stone
balustrades along the street edge, and the central black rusticated lower-church portal with
the bronze Sursum Corda statue above it. Car collision (`_collide`) keeps the full church
footprint and the projecting street terrace solid. Landmark card kept unchanged:
`"Kościół Świętego Krzyża"` — PL `"W filarze kościoła spoczywa serce Chopina."`, EN
`"Chopin's heart rests in one of its pillars."`

## 7. Night and hours

Night check: refs/swkrzyz13/streetview/CAoSF0NJSE0wb2dLRUlDQWdJRDh6WkNudmdF_h311.jpg 2026-12-14,
dusk view along Krakowskie Przedmieście showing warm cream floodlighting across the baroque east
facade and both belfry towers against the evening sky.

Family: floodlit stone
Profile: public_dark (church nave and tower windows stay dark after evening services; only warm
architectural floodlighting illuminates the cream masonry)

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | east facade, both towers, belfries, terrace and church masonry walls | warm cream | dusk to 01:00 | kit_flood(FLOOD_CREAM) |

By day and in rain: morning sun illuminates the cream east facade and makes the verdigris-green
helms and cruciform copper roof glow bright mint-green; at dusk and in rain the wet Krakowskie
Przedmieście stone paving reflects the warm cream floodlit facade and twin towers.

## 8. Detail level and budget

L3, triangle budget 5600 (a whole L3 cruciform baroque church replacing LoD2: twin 3-stage
towers with detailed fat ogee helms, sculpted east facade with Corinthian portal and statue
niches, terrace with balustrade and Sursum Corda statue, cruciform two-pitch copper roof, side
transepts, choir, polygonal chapel and NW sacristy annexes). Verified with `tools/turntable.sh
sw_krzyz`, `tools/closeups.sh sw_krzyz`, `check_mesh_quality.gd -- --site=sw_krzyz`,
`check_facade_kit.py`, `check_spec.py`, and `check_architecture.py`.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| nave_body | prism + cornice | 27.9 x 18.5 x 20.5 m | u 5.9..33.8, v -9.0..-27.5 | KRZYZ_WALL, M_STONE | 2 cruciform body |
| transepts | prism + cornices | 35.6 x 14.5 x 23.0 m | u 2.0..37.6, v -27.5..-42.0 | KRZYZ_WALL, M_STONE | 2 cruciform body |
| choir_body | prism + cornice | 14.6 x 21.8 x 23.5 m | u 12.6..27.2, v -42.0..-63.8 | KRZYZ_WALL, M_STONE | 2 cruciform body |
| cruciform_roof | two-pitch nave + hipped transepts & choir | 35.6 x 62.3 m, ridge 29.0 m | v -1.5..-63.8, crossing (19.9, -35.0) | KRZYZ_COPPER, M_STONE | 2 verdigris roof |
| sw_chapel | prism + octagonal dome | 6.3 x 21.5 m, h 12..15.5 m | u 6.3..12.6, v -42.0..-63.5 | KRZYZ_WALL, KRZYZ_COPPER_DARK | 2 church annexes |
| nw_sacristy | 3 stepped prisms + gable/hip roofs + kit_casement | 10.3 x 21.5 m, h 14..22 m | u 27.2..37.5, v -42.0..-63.5 | KRZYZ_WALL, KRZYZ_COPPER | 2 church annexes |
| towers | 2 x 3-stage prisms + kit_pilaster + kit_cornice_ring + kit_round_window | 9.0 x 9.0 x 33.5 m each | u 4.5 and 35.3, v -4.5 | KRZYZ_WALL, KRZYZ_TRIM, M_STONE | 1 twin towers |
| tower_helms | 2 x (skirt, 4-arch chamfered lantern, cornice, fat ogee bell with 4 oculi, upper bell, spire, ball, cross) | 8.4 m base, 6.9 m bell, y 33.5..57.8 m | u 4.5 and 35.3, v -4.5 | KRZYZ_COPPER, PAL_GOLD, M_STONE | 1 fat green helms |
| east_facade | 2-storey wall + kit_pilaster + kit_ledge + kit_cornice + kit_column CORINTHIAN + kit_pediment + attic | 21.8 x 28.5 m + cross 30.6 m | u 9.0..30.8, v -1.2 | KRZYZ_WALL, KRZYZ_TRIM, PAL_GOLD | 3 baroque east front |
| east_openings | kit_tenement_window ARCH_HOOD/GABLE + niches with statues + kit_door | 3 central bays + 2 tower bays | east front, y 2.5..21.0 m | PAL_IRON, PAL_GLASS_DARK, KRZYZ_OAK | 3 baroque east front |
| terrace_stairs | retaining wall + kit_bands + kit_attic BALUSTRADE + side stair flights | 37.4 x 4.8 x 3.2 m | u 1.2..38.6, v 0..4.8 | PAL_CREAM_STONE, M_STONE | 4 street terrace |
| sursum_corda | black rusticated portal + kit_door + kit_letters + bronze Christ & cross | 3.2 x 1.2 x 6.8 m | u 19.9, v 4.8 | KRZYZ_BLACK, KRZYZ_OAK, PAL_GOLD, PAL_BRONZE | 4 Sursum Corda |
| side_windows | kit_tenement_window ARCH_HOOD + kit_pilaster buttresses | 2 nave + 1 transept + 2 choir per side | south, north and west elevations | PAL_IRON, PAL_GLASS_DARK, KRZYZ_TRIM | 2 side articulation |
