# Klasztor Reformatów (Reformati Franciscans' Friary beside St Anthony's, Senatorska 31): spec

Site key `church_reformaci_klasztor` in `game/scripts/landmarks/churches.gd` (`_find_churches`
finds it by the OSM outline under `at`, `_build_church` hands it to `_build_reformaci_klasztor`):
the two-storey four-wing Reformati friary quadrangle north-east of St Anthony of Padua church
(OSM building 12816, an unnamed `monastery`; area in `tools/bake_sectors.py` `SITE_AREAS`).
Refit 2026-12-10 from Google 3D Tiles (`refs/church_antoniego/3dtiles/`), Google Street View
(`refs/church_antoniego/streetview/`), Mapillary (`refs/church_antoniego/street/`), OSM 12816,
GUGiK LoD2, and `game/data/courts.json` (Court 49). Snaps cleanly against `church_antoniego`'s
connecting wings along the inner cloister seam.

## 1. Identity
1. A **large two-storey closed four-wing quadrangle** in **warm cream plaster** arranged around an
   **open tree-filled inner courtyard** (Court 49).
2. **Continuous steep orange-red clay tile hipped roofs** forming a full closed rectangular ring
   over all four wings, punctuated by plastered chimney stacks and small roof skylights.
3. **Disciplined historic two-storey street facades** on ul. Senatorska (11 bays) and ul. Przeskok
   (9 bays): tall ground-floor white-framed casement windows under projecting **stone hood
   cornices**, shorter sill-only upper-floor casements, pale grey plinth, deep white eaves cornice,
   and **central Baroque stone entrance portals** with stone steps, dark wooden double doors,
   sculpted crest pediments and wrought-iron wall lanterns.

## 2. Massing
Frame: origin `AN_O = (-1211.2, -978.4)` (shared with `church_antoniego` for an exact zero-gap seam
along `v = -25.5`), `+u` along `AN_A = (0.7251, 0.6886)` (NW to SE), `+v` along `AN_B = (-0.6886, 0.7251)`
(NE toward SW). OSM outline 12816 spans `u = -4.8..32.7` (~37.5 m NW-SE) by `v = -66.7..-25.5`
(~41.2 m NE-SW); open inner courtyard (Court 49) spans `u = 7.2..20.4` (~13.2 m) by `v = -52.0..-33.2`
(~18.8 m). Ground `g = _ground_under(outline)` (~11.1 m).

3D check: refs/church_antoniego/3dtiles/antoniego_block_top.png 2026-12-10, checked with the eight
orbit views (`antoniego_block_h000.png`..`h315.png`) and `tools/massing_parts.py -1270,-1065,-1110,-905 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Friary NW range (Senatorska) | OSM 12816 NW wing, u -4.8..7.2, v -65.0..-25.5; LoD2 roof 13.4 m over g | 2 tall storeys (eaves ~9.0 m, hipped orange-red tile ridge ~13.4 m), 11 regular bays with central portal | fixed: upgraded from L1 flat panes to L2 hooded ground windows, casements, portal & chimneys |
| Friary NE range (ul. Przeskok) | OSM 12816 NE wing, u -4.8..30.7, v -66.7..-52.0; LoD2 roof 13.4 m over g | 2 tall storeys (eaves ~9.0 m, hipped red tile ridge ~13.4 m), 9 regular bays with Baroque stone portal, steps, crest & 2 lanterns (Street View ouxGDF7k) | fixed: exact 9-bay rhythm, Baroque portal with steps/crest, hooded ground windows, chimneys & skylights |
| Friary SE range (yard side) | OSM 12816 SE wing, u 20.4..32.7, v -66.7..-27.3; LoD2 roof 13.4 m over g | 2 storeys (eaves ~9.0 m, hipped red tile ridge ~13.4 m), 10 regular bays visible from Przeskok corner (Mapillary map_766654597378129) | fixed: real 10-bay cream elevation with casements & continuous hipped roof |
| Friary SW range (church court side) | OSM 12816 SW wing, u -3.1..32.7, v -33.2..-25.5; LoD2 roof 12.6..13.4 m | narrower 2-storey range (~7.7 m deep, eaves ~9.0 m, ridge ~12.8 m) facing inner cloister Court 50 | fixed: matched true 7.7 m wing depth and hipped roof seam with NW/SE ranges |
| Main inner courtyard (Court 49) | `game/data/courts.json` court 49: u 6.9..20.7, v -52.0..-33.0, LoD2 empty | open-to-sky tree-filled rectangular inner courtyard ringed by 2-storey cream walls and continuous hipped roofs | match (kept open void with `_collide(outline)` + `_collide(court)`, no solid roof cap) |
| St Anthony church & links (OSM 12815) | 73 x 59 m SW of v = -25.5 | Baroque church, turret, chapel, cloisters & connecting wings joining friary at v = -25.5 | differs: modelled as separate L3 site `church_antoniego` sharing the exact v = -25.5 seam |
| Kamienica Petyskusa (OSM 392) | 97 x 58 m, h 14.2 m NE across Przeskok | curved green-roofed neoclassical tenement across the NE side street | not ours: neighbouring landmark `petyskus` across ul. Przeskok |
| 1950s blocks across Senatorska (OSM 1887, 1890) | 32 x 11 m each, h 14.0 m NW | green-roofed 4-storey apartment blocks across ul. Senatorska | not ours: neighbouring residential blocks across Senatorska |
| 1950s slab & yard sheds SE (OSM 7615, 7616) | 11 x 8 m & 14 x 6 m, h 4.3 m + apartment block SE | low utility sheds and 5-storey green-roofed apartment block SE of friary yard | not ours: outside OSM 12816 zone (left to city LoD2 buildings) |

## 3. Facade, base to top

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| north-east | ul. Przeskok (toward Kamienica Petyskusa) | 135 | refs/church_antoniego/streetview/ouxGDF7k-OCWP51AsvWh4A_h186.jpg, refs/church_antoniego/streetview/ouxGDF7k-OCWP51AsvWh4A_h226.jpg, refs/church_antoniego/streetview/ouxGDF7k-OCWP51AsvWh4A_h266.jpg | yes | 9 symmetrical bays on 2 storeys: pale grey plinth, tall ground-floor white cross-bar casements with projecting stone hood cornices, central Baroque stone portal (4 steps, dark arched-top double door, sculpted crest, 2 black wall lanterns), shorter upper-floor casements with sills only, deep white cornice |
| north-west | ul. Senatorska | 225 | refs/church_antoniego/street/map_1041408371112785.jpg, refs/church_antoniego/street/map_1236663101008107.jpg | yes | 11 symmetrical bays on 2 storeys in the same cream plaster order as the NE side (ground-floor hooded casements, central entrance portal with steps in bay 6, shorter upper-floor sill-only casements, continuous grey plinth and white cornice; full 11-bay count confirmed on 3D Tiles h135/h180) |
| south-east | Inner service yard (SE corner from Przeskok) | 45 | refs/church_antoniego/street/map_766654597378129.jpg, refs/church_antoniego/street/map_312374463610538.jpg | no | 10 regular bays on 2 storeys in warm cream plaster, ground-floor hooded casements and upper-floor white cross-bar casements visible at the east corner, pale plinth, white cornice, red tile roof with dark skylight |
| south-west | Small inner cloister court (Court 50) | 315 | none (private enclosed monastic yard between friary and church; 2-storey plain cream plaster elevation read from 3D Tiles h270/h315) | no | 2-storey cream plaster inner wall with 6 regular bays of flat-pane cell windows facing Court 50 |
| courtyard | Open inner monastic courtyard (Court 49) | 0 | none (private enclosed tree-filled courtyard inside the quadrangle; 4 inward-facing 2-storey cream walls read from 3D Tiles top/h135/h180/h225) | no | four inward-facing 2-storey warm cream walls with regular cell windows (6 bays NW/SE, 5 bays NE/SW) under the continuous red tile roof ring |

- **Bay rhythms (`kit_rhythm`)**:
  - NW front (Senatorska, ~39.5 m): `[1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1]` (11 bays; bay 6 = central
    portal with stone steps and dark double door).
  - NE front (Przeskok, ~35.5 m): `[1, 1, 1, 1, 1, 1, 1, 1, 1]` (9 bays; bay 5 = central Baroque
    stone portal with 4 stone steps, cheek walls, dark double door, sculpted crest pediment and 2
    black wall lanterns).
  - SE yard face (~39.4 m): `[1, 1, 1, 1, 1, 1, 1, 1, 1, 1]` (10 bays).
  - SW inner court face (~35.8 m, visible span across Court 50): 6 bays of `kit_panes`.
  - Courtyard (Court 49) inward walls: 6 bays on NW/SE, 5 bays on NE/SW (`kit_panes`).
- **Storeys**:
  - Plinth: continuous `PAL_WARM_GRANITE` band (`g - 0.6` to `g + 0.85`).
  - Ground floor: sills at `g + 1.45`, height `2.15 m`, half-width `0.68 m`, `kit_tenement_window`
    (`Head.HOOD`, `Bars.CROSS`, white wood frames, pale stone trim/hoods) on NW and NE street fronts.
  - Upper floor: sills at `g + 5.25`, height `1.65 m`, half-width `0.64 m`, `kit_casements`
    (`Bars.CROSS`, `sill = true`, `trim = none`) on NW, NE and SE outer faces.
  - Top: deep moulded white eaves cornice (`kit_cornice_ring` at `g + 8.6`, height `0.45 m`, proud
    `0.42 m`) with `kit_shade` band directly below on street faces.

## 4. Roof
Read from `refs/church_antoniego/3dtiles/antoniego_block_top.png`, `h135.png`, `h180.png`,
`h225.png`, `h315.png`, and `street/map_766654597378129.jpg`:
- Continuous steep orange-red clay tile hipped roof ring around all four ranges (eaves `g + 9.0 m`,
  ridge `g + 13.4 m` on NW, NE and SE ranges, `g + 12.8 m` on narrower SW range), completely open
  over Court 49 (no flat deck or cap over the courtyard).
- 5 cream-plastered chimney stacks (`kit_chimney`) rising cleanly along the ridges (2 on NE ridge,
  1 on NW ridge, 1 on SE ridge, 1 at S junction).
- Small dark roof skylights flush on the outer orange-red tile slopes (read from `crop_h135`,
  `crop_h225`, `map_766654597378129.jpg`).

## 5. Colour and material
Three colours kept cleanly apart:
1. **Wall**: warm cream plaster `RFM_WALL` (`#e6dec9`, measured from Street View `ouxGDF7k_h226.jpg`
   and Mapillary `map_766654597378129.jpg`, clearly warmer than the church's crisp white `#f0ece2`).
2. **Accent**: orange-red clay tile roof `RFM_ROOF` (`#c4603d`, matching the church) + pale warm-grey
   plinth `RFM_PLINTH` (`#b8b1a2`, near `PAL_WARM_GRANITE`) + dark brown oak portals (`PAL_OAK` /
   `#3c241d`).
3. **Window frames & cornice**: crisp off-white painted wood frames and stone cornice/hoods
   `RFM_TRIM` (`#f2eee5`, near `PAL_WHITE_STONE`), clearly lighter than the warm cream plaster.

All geometry uses existing `M_STONE` and `M_PANE` in the shared building mesh. No new material,
shader instruction, light or MultiMesh.

## 6. Ground
- Stone entrance steps (4 risers with low cheek walls) projecting cleanly at the NE Przeskok portal
  and a low step at the NW Senatorska portal.
- Car collision via `_collide(outline)` on the outer perimeter AND `_collide(court)` around the
  open inner courtyard ring (same void pattern as Hotel Saski).
- Landmark card: "Klasztor Reformatów".

## 7. Night and hours
Night check: no night photo (local street captures and web searches show daylight and dusk views only), family default.
Family: residential grid
Profile: flats_warm (monastic cells lit sparingly flat-by-flat in warm tones; `kit_flat(7.0)`
beside `kit_night("flats_warm")`)

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | - | - | - | quiet Franciscan friary cells lit sparingly flat-by-flat by flats_warm profile with no exterior floodlight |

By day and in rain: the warm cream NW Senatorska range catches the low western golden-hour sun
against its bright orange-red roof; in rain at night the wet street reflects warm isolated cell
windows without washing out the nearby softly floodlit church front.

## 8. Detail level and budget
L2, triangle budget 2000 (estimated 1564 via `tools/facade_budget.py`, +28% headroom, well under L2
limit 3000).
Shots: `tools/turntable.sh church_reformaci_klasztor`, `tools/closeups.sh church_reformaci_klasztor`.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| outer_shell | prism + kit_cornice_ring + kit_ledge_ring | 37.5 x 41.2 m, eaves 9.0 | OSM 12816 outline | RFM_WALL, RFM_TRIM, RFM_PLINTH | closed 2-storey cream quadrangle |
| court_walls | 4 inward walls + cornice + kit_panes | 13.2 x 18.8 m open court | Court 49 inside quadrangle | RFM_WALL, RFM_TRIM, PAL_GLASS_DARK | open tree-filled monastic courtyard |
| hip_roofs | 4 joined sloped hip roofs + skylights | eaves 9.0, ridge 12.8..13.4 | over all 4 ranges around Court 49 | RFM_ROOF, PAL_DARK_STEEL | continuous orange-red tile roof ring |
| chimneys | 5 kit_chimney stacks | 1.0 x 0.6 x 2.0 m each | along NE, NW, SE ridges | RFM_WALL, RFM_TRIM | monastic roof chimneys |
| nw_facade | kit_tenement_window HOOD (10), kit_casements CROSS (11), kit_door + steps, kit_shade | 39.5 m, 11 bays | NW Senatorska range | RFM_TRIM, PAL_GLASS_DARK, PAL_OAK | 11-bay Senatorska friary front |
| ne_facade | kit_tenement_window HOOD (8), kit_casements CROSS (9), Baroque portal + steps + crest + lanterns, kit_shade | 35.5 m, 9 bays | NE Przeskok range | RFM_TRIM, PAL_GLASS_DARK, PAL_OAK, PAL_IRON | 9-bay Przeskok front with Baroque portal |
| se_sw_facades | kit_casements CROSS (20 SE), kit_panes (12 SW) | 39.4 m SE, 35.8 m SW | SE yard & SW Court 50 walls | RFM_TRIM, PAL_GLASS_DARK | yard and inner cloister elevations |
