# Kościół św. Antoniego Padewskiego (St Anthony of Padua), Senatorska 31: spec

Site key `church_antoniego` in `game/scripts/landmarks/churches.gd` (`_find_churches` finds it by
the OSM outline under `at`, `_build_church` hands it to `_build_antoniego`). Refit 2026-12-10
against Google 3D Tiles (`refs/church_antoniego/3dtiles/`), Google Street View
(`refs/church_antoniego/streetview/`), Mapillary street frames (`refs/church_antoniego/street/`),
15 Wikimedia Commons photos (`refs/church_antoniego/photos/`), OSM outline 12815, and GUGiK LoD2.
Forms one coherent historic Franciscan block together with the adjacent Reformati friary quadrangle
(`church_reformaci_klasztor`, spec `docs/landmarks/specs/reformaci_klasztor.md`) sharing the seam
along the inner cloister courtyard (Court 50).

## 1. Identity
1. A **white-plastered Baroque church** under **steep orange-red tile roofs** (gabled front, hipped
   chancel and transept ends) with pale green copper roofs on its SW aisle, link wing and sacristy.
2. A **slim slate-grey octagonal crossing turret (sygnaturka)** on the chancel ridge with four
   quatrefoil openings, a **patinated green copper double onion**, an open 8-columned lantern, a
   gold orb and a wrought-iron cross.
3. The **flat two-storey classicist front** on the cross square: paired pilasters, a **flush**
   pedimented portal (no projecting porch), circular relief medallion, orange-red tile mid-storey
   ledge, large segmentally-arched upper window under a curved hood, and a triangular pediment with
   a painted round oculus, shoulder urns and an iron cross.
4. The **octagonal chapel (Kaplica Matki Bożej)** SW of the front under an **orange-red tile
   pyramidal roof** and a **dark copper baroque onion lantern**, joined by a green-copper-roofed
   link wing.
5. The **cross square forecourt** on ul. Senatorska enclosed by two **red-roofed arcaded cloister
   wings (krużganki)** terminating in two **flat-roofed classicist square gate pavilions** with
   paired Tuscan columns, arched portals and panelled attics, plus a low stone-and-iron fence wall
   and the central wooden crucifix.
6. Two **orange-red tile connecting wings** on the church's NE flank joining it directly into the
   Reformati friary quadrangle around the small inner cloister court (Court 50).

## 2. Massing
Frame: origin `AN_O = (-1211.2, -978.4)`, `+u` along `AN_A = (0.7251, 0.6886)` (NW front toward SE
chancel), `+v` along `AN_B = (-0.6886, 0.7251)` (SW toward octagonal chapel and Saxon Garden),
`-v` NE toward the Reformati friary quadrangle. Ground `g = _ground_under(outline)` (~11.4 m;
terrain rises to ~12.6 m under the nave).

3D check: refs/church_antoniego/3dtiles/antoniego_block_top.png 2026-12-10, checked with the eight
orbit views (`antoniego_block_h000.png`..`h315.png`) and `tools/massing_parts.py -1270,-1065,-1110,-905 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Church nave & chancel (OSM 12815 core) | h 10.9 m avg, LoD2 roof 22..25 m over g (~35.4 m abs) | 43.6 x 14.2 m white Baroque body, eaves ~16 m, steep orange-red tile gable front & hipped SE chancel ridge ~22.8 m | match |
| Crossing turret (sygnaturka) | LoD2 peak 34 m over g (~45.4 m abs) | slim dark slate octagon on chancel ridge past crossing, green copper double onion, open lantern, gold orb & cross to ~34.5 m | match |
| SW & NE transept arms | LoD2 ridge ~21.8 m over g (~33.2 m abs) | full eaves ~16 m, hipped orange-red tile roofs to ~20.2 m with small peak crosses | match |
| SW aisle & SW sacristy annex | LoD2 ~10 m over g (~21.6 m abs) | low white annexes (eaves ~7.2 m / ~6.8 m) under pale green patinated copper lean-to & hipped roofs | fixed: SW sacristy gets hipped green copper roof matching photos 05/09/10 |
| NE aisle & NE sacristy annex | LoD2 ~10 m over g (~21.5 m abs) | low white aisle and SE annex under dark slate-grey metal roof (not green copper) | fixed: NE sacristy recoloured to slate-grey roof per 3D Tiles h225/h315 |
| Front porch (old model mistake) | OSM 12815 front has shallow 0.4 m pilaster breaks only | NO projecting 2-column porch on church front (photos 04/13 show flush pedimented door; old model mistook SW gate pavilion in photo 06) | fixed: removed non-existent projecting porch, built flush pedimented portal & medallion |
| SW link wing & octagonal chapel | LoD2 link ~9.8 m, chapel ~13.7 m over g | 1-2 storey white link under pale green copper gabled roof; octagonal white chapel (r ~5.6 m, eaves ~8.6 m) with red tile pyramid (~12.6 m) & dark copper baroque onion lantern (~16.5 m) | fixed: link roof changed to green copper, chapel lantern rebuilt with onion bulb |
| SW & NE cloister wings (krużganki) | OSM 12815 arms u -24..-1, v +14.8..+18.8 and -25.5..-22.0; LoD2 ~8 m | 1-storey white arcaded galleries (eaves ~4.8 m, red tile pitched roof ~6.3 m), open arches facing cross square, blind arches outside | fixed: matched exact OSM footprint, added outer blind arches and inner arcades |
| SW & NE gate pavilions on Senatorska | OSM 12815 end squares ~6 x 5.8 m; LoD2 ~8 m | white classicist cubic pavilions (~7.2 m to panelled solid attic), flat pale green-grey sheet roof inside parapet, paired Tuscan columns framing arched portals (NO red hipped roofs) | fixed: replaced fake red hipped roofs with flat green-grey roofs and classicist attics |
| NW & SE connecting wings to friary | OSM 12815 projections v -25.5..-12.9 around Court 50; LoD2 ~11..12 m | 2-storey white/cream wings with orange-red tile pitched/hipped roofs bridging church NE flank to friary SW wall around small inner cloister court (Court 50) | fixed: built both connecting wings closing the gap between church and friary |
| Reformati friary quadrangle (OSM 12816) | 36 x 40 m, LoD2 roof 14..16 m over g | 2-storey cream-plaster 4-wing quadrangle around tree-filled Court 49 under continuous red tile hipped roofs | differs: modelled as separate site `church_reformaci_klasztor` (L2) snapping cleanly at v = -25.5 |
| Parish yard outbuildings (OSM 7615, 7616) | 11 x 8 m & 14 x 6 m, h 4.3 m SE of chancel | low 1-storey flat-roofed white/grey utility shed and terrace outside OSM 12815/12816 | not ours: outside landmark zone (left to map LoD2 buildings in the parish yard) |
| Kamienica Petyskusa (OSM 392) | 97 x 58 m, h 14.2 m NE across street | curved green-roofed neoclassical tenement across Przeskok | not ours: neighbouring landmark `petyskus` across the side street |
| 1950s blocks across Senatorska (OSM 1887, 1890) | 32 x 11 m each, h 14.0 m NW across street | 4-storey post-war apartment blocks with green roofs across ul. Senatorska | not ours: neighbouring residential blocks across Senatorska |
| Historic house SW (OSM 4577) | 23 x 11 m, h 10.9 m SW across garden path | 2-storey hipped-roof annex beside Blue Palace across Saxon Garden path | not ours: neighbouring Blue Palace annex outside our zone |
| School pavilion & sports pitch SE (OSM 9825) | 21 x 19 m, h 7.6 m SE of garden | low grey flat-roofed school building beside the green sports pitch | not ours: neighbouring school complex SE of the parish garden |

## 3. Facade, base to top

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| north-west | Cross Square & ul. Senatorska | 225 | refs/church_antoniego/photos/04.jpg, refs/church_antoniego/photos/06.jpg, refs/church_antoniego/photos/13.jpg | yes | flat two-storey classicist front with paired pilasters, flush pedimented dark double door, circular relief medallion, red-tile mid cornice, large segmentally-arched upper window with curved hood, pediment with painted oculus and iron cross; flanked by arcaded cloister wings, two classicist flat-roofed gate pavilions with paired Tuscan columns and arched portals, and low stone-and-iron forecourt wall |
| south-west | Saxon Garden path | 315 | refs/church_antoniego/photos/01.jpg, refs/church_antoniego/photos/02.jpg, refs/church_antoniego/photos/15.jpg | yes | octagonal chapel with corner pilasters, white-framed 2x2 casements, red tile pyramid and dark copper onion lantern; green-roofed link wing; 3-bay nave clerestory with segmentally-arched dark gridded windows and horizontal oval oculi over green aisle lean-to; projecting transept arm with hipped roof and cross; 2-bay chancel clerestory over green-roofed sacristy with 3 round-headed windows |
| south-east | Parish garden (chancel end) | 45 | refs/church_antoniego/photos/05.jpg, refs/church_antoniego/photos/08.jpg, refs/church_antoniego/photos/09.jpg | no | white plastered chancel end wall with one central segmentally-arched gridded window, one oval oculus under the eaves cornice, hipped orange-red tile roof with iron cross, flanked by green SW sacristy and dark slate NE sacristy |
| north-east | Inner cloister court (Court 50, toward friary) | 135 | none (private enclosed monastic yard between church and friary; 2-storey connecting wings, NE transept and clerestory read from 3D Tiles h180, h225, h315) | no | NE transept arm under hipped red roof with one arched window, 3-bay clerestory, dark-slate sacristy, and NW & SE two-storey red-roofed connecting wings framing the small inner court |

- **NW front (base to top)**:
  - Base (`g` to `g + 9.5`): width 18.4 m (nave 14.2 m + flanking lower side returns with scroll
    volutes and urns); 3 bays (`kit_rhythm` `[1, 1.4, 1]`) framed by paired flat pilasters
    (`kit_pilaster`), central flush dark brown double door (`kit_door`) under a triangular pediment
    (`kit_pediment`) and stone circular medallion, flanked by two small square ground-floor windows
    and two black wrought-iron wall lanterns; capped by a strong moulded cornice with an orange-red
    tile drip ledge (`g + 9.5`).
  - Upper tier (`g + 9.8` to `g + 16.0`): width 14.2 m, paired pilasters at corners and flanking the
    central bay; one tall segmentally-arched dark multi-pane window (`2.8 x 3.6 m`, `PAL_IRON`
    gridded frame) under a projecting curved hood moulding.
  - Top (`g + 16.0` to `g + 22.1`): triangular pediment (`kit_pediment`) with painted round oculus
    (`r = 0.95 m`), two shoulder statue/urn finials, and tall wrought-iron cross (`g + 22.1..24.4`).
- **Forecourt cloister wings & gate pavilions**:
  - Two cubic white classicist gate pavilions (`6.0 x 5.8 m`, height `g + 7.2 m`) on Senatorska with
    paired Tuscan columns (`kit_column`), tall arched gateway openings (`kit_gateway`), blind side
    arches (`map_1933165707153257.jpg`), deep entablature and panelled solid rectangular attic
    (`kit_attic WALL`) concealing flat pale green-grey sheet roofs.
  - Cloister wings (`g + 4.8 m` eaves, red tile pitched roof to `g + 6.3 m`): open round-headed
    arcades (`kit_arcade`, 7 bays SW, 6 bays NE, `lights = false`) facing the cross square; blind
    recessed arched panels facing outside (`map_1933165707153257.jpg`).
- **SW & SE sides**:
  - Nave clerestory (`3` bays, `[1, 1, 1]`): segmentally-arched dark gridded windows (`kit_casement`,
    `Bars.GRID`, `PAL_IRON` frame) + horizontal oval oculi directly under the main eaves cornice.
  - Chancel SW clerestory (`2` bays, `[1, 1.2]`) + SE end (`1` bay): matching gridded windows and
    oval oculi. SW sacristy (`3` bays): round-headed dark windows (`kit_round_window`).
  - Octagonal chapel: 6 visible facets with corner pilasters and white-framed 2x2 casements
    (`kit_casement`, `PAL_WHITE_STONE` frame, `Bars.CROSS`).
- **Connecting wings (NW & SE around Court 50)**:
  - 2-storey white/cream plastered links with regular `kit_panes` windows facing Court 50 and
    orange-red tile pitched/hipped roofs joining cleanly to `church_reformaci_klasztor` at `v = -25.5`.

## 4. Roof
Read from `refs/church_antoniego/3dtiles/antoniego_block_top.png` and Commons photos `01.jpg`,
`02.jpg`, `03.jpg`, `05.jpg`, `09.jpg`, `11.jpg`:
- Main nave & chancel: steep gabled front, hipped SE chancel end, orange-red clay tiles (`#c4603d`),
  ridge `g + 22.6 m`, small wrought-iron cross on SE hip apex.
- Transept arms (SW & NE): hipped orange-red tile roofs meeting main roof at `g + 20.2 m`, small
  iron cross on SW apex.
- Crossing turret (sygnaturka, at `u = 28.5, v = -3.4`): slate-grey octagonal shaft (`#4c5156`)
  with 4 dark quatrefoil oculi, patinated green copper lower onion (`#5f8f7e`), open 8-columned
  green-copper lantern over dark void, upper copper onion + spirelet, gold orb (`PAL_GOLD`), iron
  cross to `g + 34.5 m`.
- SW aisle, SW link wing & SW sacristy: pale green patinated copper lean-to and hipped roofs (`#6f9a8a`).
- NE sacristy: dark slate-grey metal roof (`PAL_ROOF_DARK`).
- Octagonal chapel: 8-sided orange-red tile pyramidal roof (`g + 8.7..12.6 m`) crowned by a dark
  weathered-copper/bronze baroque octagonal lantern with onion dome, gold orb and cross (`g + 16.5 m`).
- Cloister wings & NW/SE connecting wings: orange-red tile pitched/hipped roofs.
- SW & NE gate pavilions: flat pale green-grey copper/sheet roofs tucked behind solid white attics.

## 5. Colour and material
Three colours kept cleanly apart:
1. **Wall**: warm church white plaster `AN_WALL` (`#f0ece2`, near `PAL_WHITE_STONE`) with pale grey
   plinths (`PAL_WARM_GRANITE`) and subtle trim `AN_TRIM` (`#ded7c7`).
2. **Accent**: orange-red clay roof tiles `AN_ROOF` (`#c4603d`, measured from photos 01/05/09) and
   patinated green copper `AN_COPPER` (`#5f8f7e` / `PAL_PATINA_COPPER`) on turret onions, SW aisle,
   link wing, sacristy and gate pavilion roofs; dark bronze/copper (`PAL_BRONZE`) on chapel lantern.
3. **Window frames & ironwork**: dark wrought-iron `PAL_IRON` (`#2a2c2f`) for church clerestory
   gridded windows, crosses and forecourt railings; crisp `PAL_WHITE_STONE` (`#ebe8df`) for the
   octagonal chapel's 2x2 wooden casements; dark oak `PAL_OAK` / `AN_DOOR` (`#3a2f28`) for doors.

All geometry uses existing `M_STONE`, `M_PANE` and `M_LAMP` (if any) in the shared building mesh.
No new material, shader instruction, light or MultiMesh.

## 6. Ground
- Enclosed **cross square** on ul. Senatorska between the two gate pavilions: low weathered plaster
  plinth wall (`g + 1.3 m`) with thin dark iron railing line along Senatorska (`u ≈ -27.5`), and
  the central tall dark-wood **crucifix** inside a low octagonal fenced flowerbed (`u = -14.5, v = -3.4`).
- Car collision via `_collide(outline)` around the OSM 12815 perimeter (keeping Senatorska clear).
- Landmark card: "Kościół św. Antoniego Padewskiego".

## 7. Night and hours
Night check: refs/church_antoniego/street/map_1041408371112785.jpg 2024-09-05 (evening dusk capture along Senatorska showing unlit pediment and NE gate pavilion; full-dark night photo unavailable locally and escalated for the lane session).
Family: floodlit stone
Profile: public_dark (nave, clerestory and chapel windows stay dark after evening services; subtle
soft stone wash on the historic front and gate pavilions only)

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | church NW front facade and flanking Senatorska gate pavilions | soft warm cream | dusk to 01:00 | kit_flood(FLOOD_SOFT) |

By day and in rain: the white NW front and red tile roofs catch the late afternoon golden sun from
the west-northwest; in rain at night the wet Senatorska asphalt reflects the soft warm-cream wash
from the church pediment and the two classicist gate pavilions below the darker sky silhouette of
the turret.

## 8. Detail level and budget
L3, triangle budget 3400 (estimated 2720 via `tools/facade_budget.py`, +25% headroom, well under L3
limit 8000).
Shots: `tools/turntable.sh church_antoniego`, `tools/closeups.sh church_antoniego --rain`.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| nave_chancel | prism, gable, hip, kit_ledge_ring | 43.6 x 14.2 m, eaves 16, ridge 22.6 | u -2.1..41.5, v -10.5..3.7 | AN_WALL, AN_TRIM, AN_ROOF | Baroque nave and hipped chancel |
| transept | 2 prisms, hipped roofs, 2 crosses | 7.6 x 24.6 m, eaves 16, ridge 20.2 | u 19.3..26.9, v -16.8..7.8 | AN_WALL, AN_TRIM, AN_ROOF | SW and NE projecting transept arms |
| aisles_sacristies | boxes, lean-to & hipped roofs | aisles 2 m, sacristies 4..7.8 m deep | flanking nave and chancel | AN_WALL, AN_COPPER, PAL_ROOF_DARK | green copper SW aisle/sacristy & slate NE sacristy |
| turret | 8-gon shaft, 4 quatrefoils, 2 frustum onions, 8-col lantern, orb, cross | r 1.55 m, y 20.2..34.5 | u 28.5, v -3.4 on ridge | AN_SLATE, AN_COPPER, PAL_GOLD, PAL_IRON | signature crossing sygnaturka |
| front_facade | kit_pilaster, kit_ledge, kit_door, kit_pediment, kit_casement, kit_shade, oculus, urns, cross | 18.4 m base, 14.2 m upper, apex 22.1 | u -2.1, v -12.9..5.5 | AN_WALL, AN_TRIM, AN_ROOF, AN_DOOR, PAL_IRON | flat classicist front (no porch) with pediment & oculus |
| church_windows | kit_casement GRID, kit_round_window, oval oculi | 1.4..2.4 m wide | nave, transept, chancel, sacristy walls | PAL_IRON, PAL_GLASS_DARK, AN_TRIM | segmentally-arched gridded windows and upper oculi |
| link_and_chapel | box + green copper gable, 8-gon prism + pilasters + red pyramid + bronze onion lantern + kit_casement CROSS | link 8.2 x 13.5 m, chapel r 5.6 m, top 16.5 | SW of front, chapel at (4.3, 24.3) | AN_WALL, AN_COPPER, AN_ROOF, PAL_BRONZE, PAL_WHITE_STONE | SW link wing and octagonal chapel |
| gate_pavilions | 2 prisms, kit_attic WALL, kit_column TUSCAN, kit_gateway, flat green roofs | 6.0 x 5.8 m, h 7.2 m each | u -30.2..-24.1 SW and -27.3..-21.7 NE | AN_WALL, AN_TRIM, AN_COPPER, AN_DOOR | two flat-roofed classicist Senatorska gate pavilions |
| cloister_wings | 2 boxes + pitched red roofs, kit_arcade (6 & 7 bays), blind outer arches | 3.5..4.0 m deep, eaves 4.8, ridge 6.3 | flanking cross square SW & NE | AN_WALL, AN_TRIM, AN_ROOF, AN_DOOR | arcaded krużganki galleries |
| connecting_wings | 2 two-storey boxes + pitched/hipped red roofs + kit_panes | NW 11 x 12.6 m, SE 10 x 9.8 m | v -25.5..-12.9 around Court 50 | AN_WALL, AN_ROOF, PAL_GLASS_DARK | links joining church to friary quadrangle |
| forecourt_ground | low plinth wall + iron rail bar + central wooden crucifix in octagonal bed | wall 35 m x 1.3 m, cross h 5.2 m | along Senatorska & u -14.5, v -3.4 | PAL_WARM_GRANITE, PAL_IRON, PAL_OAK | Senatorska fence wall and cross square crucifix |
