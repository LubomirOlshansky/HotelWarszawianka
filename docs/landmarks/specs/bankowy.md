# Plac Bankowy's west palaces (`ratusz`, `wojewodzki`, `gielda`): spec

Site keys `ratusz` (Pałac Komisji Rządowej Przychodów i Skarbu / Urząd Miasta Stołecznego Warszawy),
`wojewodzki` (Mazowiecki Urząd Wojewódzki / Pałac Ministra Skarbu), and `gielda` (Gmach Giełdy i
Banku Polskiego) in `game/scripts/landmarks/old_town.gd` (`_build_ratusz`, `_build_wojewodzki`,
`_build_gielda`, `_bank_colonnades`, `_bank_portico`). Reworked 2026-12-15 from Google 3D Tiles
(`refs/bankowy_area/3dtiles/`), Google Street View (`refs/bankowy_wp/streetview/`), and Mapillary
night photos (`refs/bankowy_wp/night/`). All three sites use `"model": true` in `SKINS` (replacing
merged LoD2 run `lod2[3100]` for `ratusz`+`wojewodzki` and `lod2[3646]` for `gielda`) so every
facade, arcade, pediment, and roof pitch matches the photos without LoD2 shader-grid artifacts.

## 1. Identity

Antonio Corazzi's monumental classical ensemble along the entire west side of Plac Bankowy
(1823–1830), ~225 m long from Al. Solidarności to ul. Elektoralna:

1. **Ratusz (`ratusz`)**: U-shaped pale ochre-cream palace opening east into a cour d'honneur,
   flanked by two 2-storey projecting **Ionic colonnade pavilions** (each with a sculpted
   coat-of-arms trophy over the entablature) and two 4-column courtyard porches, with a **giant
   6-column Corinthian portico under a triangular pediment and green copper gable roof** at the
   back of the courtyard, all under **green copper hipped roofs**.
2. **Mazowiecki Urząd Wojewódzki (`wojewodzki`)**: Strictly symmetrical ~80 m classical palace
   front with a continuous **17-bay round-arched ground arcade** (`3 + 3 + 5 + 3 + 3`), three
   projecting 2-storey arched pavilions (`3`, `5`, `3` tall round-arched windows) linked by two
   balustraded open terraces, a recessed 3-storey rear slab with a **central 3-storey risalit
   flying the Polish flag**, and a **dark grey low-slope sheet roof** (not green copper).
3. **Gmach Giełdy i Banku Polskiego (`gielda`)**: L-shaped 2-storey corner bank with a **7-bay
   east front** (heavy rusticated ground-floor round arches + 7 huge round-arched dark-brown
   windows), a **rounded corner rotunda** (7 curved rusticated ground arches, 7 open upper
   loggia arches with black wrought-iron balustrades, 16-window cream drum, and **shallow ribbed
   green copper dome** with lantern), and a **south-west wing on ul. Elektoralna** (6 open
   rusticated arches + 5 blind-arch bays, rectangular brown-framed upper windows with iron French
   balconies) under **green copper hipped roofs**.

## 2. Massing

3D check: refs/bankowy_area/3dtiles/bankowy_area_top.png 2026-12-15, with the eight orbit views (`bankowy_area_h000.png` .. `bankowy_area_h315.png`) and `tools/massing_parts.py -1630,-1070,-1450,-870 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| `ratusz` main west block (-1602, -993) | OSM parts h 17.5 m, 78 x 20 m; merged in LoD2[3100] max h 24.2 m | 3-storey west range (eave ~17.2 m) with green copper hipped roof (ridge ~22.4 m) and chimneys | fixed: rebuilt as full model with exact 3-storey massing and green copper hipped roof |
| `ratusz` central portico (-1594, -1002) | 6+2 OSM columns h 16.8 m over mh 6.6 m; old code built flat attic to 21.2 m | 5-arch rusticated base (0..6.6 m), 6 giant columns (6.6..16.8 m), entablature (16.8..18.4 m), large triangular pediment (18.4..22.6 m) with green copper gable roof and flagpole | fixed: replaced flat box attic with triangular pediment, relief tympanum, copper gable roof and flagpole |
| `ratusz` north & south rear wings (-1587,-1038; -1563,-985) | OSM parts h 14.2–17.5 m, 29 x 12 m each; 4-col porches h 10.2 m | 3-storey wings (eave ~15.4 m, green copper hipped roofs to ~19.5 m) with 4-column Ionic courtyard porches (and south garden porch) | fixed: rebuilt with 3-storey wings, copper hipped roofs and mapped 4-column porches |
| `ratusz` north & south colonnade pavilions (-1551,-1048; -1531,-1009) | OSM parts h 10.9–11.6 m, 22 x 10 m; 12 mapped columns each (mh 1.6, h 10.2 m) | 2-storey projecting pavilions (eave ~11.6 m, green copper hipped roofs to ~15.4 m) wrapped by Ionic colonnades and crowned by sculpted trophies | fixed: rebuilt pavilion cores, green copper roofs and trophies behind the kept mapped-column colonnades |
| `wojewodzki` rear main slab (-1524, -954) | OSM parts h 17.5–21.5 m, 81 x 17 m; merged in LoD2[3100] with wrong green roof | 3-storey + high attic slab (~80 x 14 m, eave 17.6 m, parapet 20.4 m) with dark grey low-slope sheet roof (~21.4 m) and vents | fixed: built as full model with dark grey sheet roof (`PAL_ROOF_DARK`), not green copper |
| `wojewodzki` central 3-storey risalit (-1512, -959) | OSM part h 21.1 m, 16 x 15 m | Central 20 m wide 3rd-floor rise above the 5-bay front pavilion (parapet 21.8 m), dark grey roof and flagpole with Polish flag | fixed: added distinct central risalit box, attic parapet and flagpole |
| `wojewodzki` front arcaded pavilions & links (-1511,-960; -1521,-993; -1488,-935) | OSM piers h 7.6 m, end pavilions h 14.2–14.9 m, terrace links h 8.3 m; LoD2 leaves black holes at ground arcades | Continuous 17-bay ground arcade (0..6.6 m), three 2-storey arched pavilions (`3+5+3`, eave 13.8 m, balustrade to 15.0 m), two open balustraded terrace links (7.5..8.9 m) | fixed: built complete 3D open 17-bay ground arcade, three 2-storey pavilions and two terrace links |
| `gielda` east straight wing (-1480, -915) | OSM part h 14.2 m, 30 x 16 m; LoD2[3646] | 2-storey wing (7 bays, ground rusticated arcade 0..7.1 m, upper 7.5..14.4 m) with green copper hipped roof to 18.6 m | fixed: rebuilt with 7-bay open rusticated arcade, tall arched windows and green copper hipped roof |
| `gielda` corner rotunda & dome (-1480, -895) | OSM drum h 17.5–17.8 m, r 12.1 m; 8 corner piers r 15.8 m; LoD2[3646] | 7-bay curved open rusticated ground arcade (0..7.1 m), 7-bay open upper loggia with iron rails (7.5..14.4 m), 16-window drum (14.4..18.6 m), shallow ribbed green copper dome (18.6..23.2 m) + lantern (24.1 m) | fixed: kept rotunda geometry, added rusticated piers, open upper loggia with iron railings, inner curved wall and ribbed copper dome |
| `gielda` south-west Elektoralna wing (-1488,-879; -1511,-864) | OSM parts h 14.2 m, ~46 x 16 m; LoD2[3646] | 2-storey wing (6 open rusticated arches + 5 blind-arch bays, eave 14.4 m) with green copper hipped roof to 18.6 m | fixed: rebuilt with 6 open arches, 5 blind-arch bays, upper French balconies and green copper roof |
| Neighbour north of `ratusz` (-1597, -1062) | LoD2[3374], h 17.5 m | Adjacent Al. Solidarności corner tenement, separate roofline and grey roof | not ours: neighbouring tenement outside `ratusz` footprint, stays LoD2 |
| Courtyard outbuildings (-1592,-961; -1606,-1058) | LoD2[2830], LoD2[2167], h 4.3 m | Low yard sheds behind the palace wings | not ours: low service sheds outside the palace outlines, stay LoD2 |

## 3. Facade, base to top

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| `ratusz` east front & courtyard | Plac Bankowy | 90 | refs/bankowy_wp/streetview/grFbfVH44MjqalfXbkRtXw_h248.jpg, refs/bankowy_wp/streetview/pC5GFaOR3NFqZpZR6MH7XQ_h270.jpg | yes | Two 2-storey Ionic colonnade pavilions (8 front + 4 return columns, sculpted trophies on roof edge), 3-storey courtyard wings with 4-column porches, central 6-column Corinthian portico on 5-arch rusticated base under large triangular pediment with flagpole, flanked by 5+5 bays of 3-storey rectangular windows |
| `ratusz` west park front | Ogród / west park | 270 | none (tree-screened rear park with no street access; rhythm read from 3D Tiles h045 and h000) | no | 3-storey ochre-cream park front, ~21 rectangular window bays, slight central projection, green copper hipped roof |
| `ratusz` south yard side | inner parking yard | 0 | none (closed interior parking yard; read from 3D Tiles h000 and h045) | no | 3-storey wing with 4-column Ionic garden porch and rectangular windows |
| `wojewodzki` east front | Plac Bankowy | 90 | refs/bankowy_wp/streetview/pC5GFaOR3NFqZpZR6MH7XQ_h230.jpg, refs/bankowy_wp/streetview/CAoSF0NJSE0wb2dLRUlDQWdJRHFqWlQ2eWdF_h215.jpg | yes | Continuous 17-bay round-arched ground arcade (`3+3+5+3+3`), three projecting 2-storey pavilions (`3`, `5`, `3` tall round-arched dark-brown windows with stone sill balustrades and roof balustrades), two balustraded terraces over 3+3 wide arches, recessed 3-storey rear slab (`7+5+7` rectangular white-framed windows), central 3-storey risalit with attic and Polish flag |
| `wojewodzki` west yard front | inner parking yard | 270 | none (closed rear parking yard; read from 3D Tiles h045 and h090) | no | Long 3-storey cream rear facade (~21 bays), arched/rusticated ground floor, hooded 2nd-floor windows, plain 3rd-floor windows, dark grey roof |
| `gielda` east straight wing | Plac Bankowy | 90 | refs/bankowy_wp/streetview/CAoSF0NJSE0wb2dLRUlDQWdJRHFqWlQ2eWdF_h215.jpg, refs/bankowy_wp/streetview/pC5GFaOR3NFqZpZR6MH7XQ_h230.jpg | yes | 7 bays of heavy rusticated round ground arches under belt cornice, 7 huge round-arched multi-pane dark-brown windows with ochre archivolts, deep overhanging cornice, green copper hipped roof |
| `gielda` south-east rotunda corner | Plac Bankowy / Bielańska | 45 | refs/bankowy_wp/streetview/5Cwh5h71fdYbhrsITQnaYA_h308.jpg | yes | 7 curved heavy rusticated ground arches on 8 piers with recessed doors, belt cornice, 7 open upper round-arched loggia bays with smooth piers and black wrought-iron balustrades, 16-window drum, shallow ribbed green copper dome |
| `gielda` south-west wing | ul. Elektoralna | 0 | refs/bankowy_wp/streetview/5X9lfGHRvJkHbWgNv8MdCw_h330.jpg | yes | 6 open rusticated ground arches (east half) + 5 blind round arches with small windows (west half), 11 rectangular dark-brown multi-pane upper windows (6 with black iron French balconies), cornice and green copper hipped roof |
| `gielda` north-west inner court | inner courtyard | 225 | none (private inner court; read from 3D Tiles h045 and h090) | no | Curved drum rear and 2-storey cream wings with arched ground openings and rectangular upper windows |

Bay rhythms (`kit_rhythm`):
- `ratusz` main courtyard wings flanking portico: `[1, 1, 1, 1, 1]` (5 bays north + 5 bays south of portico), 3 storeys (`kit_tenement_window` `Head.HOOD` floor 2, `kit_casement` `Bars.CROSS` white frames floor 3, rusticated ground floor).
- `ratusz` inner courtyard north/south wings: `[1, 1, 1, 1, -3, 1, 1, 1, 1]` around the 4-column Ionic porches.
- `wojewodzki` east front: `3 + 3 + 5 + 3 + 3` = 17 ground arches (`kit_open_arcade`); upper pavilions `3`, `5`, `3` tall `kit_tenement_window(..., Head.ARCH_HOOD, Bars.GRID)` dark-brown frames; rear slab `7` + `5` + `7` white-framed `kit_casements(..., Bars.CROSS)`.
- `gielda` east straight wing: 7 bays `kit_open_arcade(..., rusticated := true)` + 7 `kit_tenement_window(..., Head.ARCH_HOOD, Bars.GRID)` dark-brown frames.
- `gielda` Elektoralna wing: 6 bays `kit_open_arcade(..., rusticated := true)` + 5 blind-arch bays (`kit_gateway` + ground casements), upper 6 `kit_french_balcony` + 5 `kit_casements(..., Bars.GRID)`.

## 4. Roof

Read from `refs/bankowy_area/3dtiles/bankowy_area_top.png` and orbit views `h225`, `h270`, `h315`, `h045`:
- **`ratusz`**: Patinated **green copper** (`PAL_PATINA_COPPER` `#74a08d`) hipped roofs across the main U-shaped block (ridge ~22.4 m), both side wings (ridge ~19.5 m), and both lower front colonnade pavilions (ridge ~15.4 m); a **green copper gable roof** behind the central portico's triangular pediment with a white flagpole; pale stone chimneys (`kit_chimney`) along the main and wing ridges.
- **`wojewodzki`**: **Dark grey low-slope sheet roof** (`PAL_ROOF_DARK` `#565c62`) behind pale stone attic parapets across the rear slab (~21.4 m) and central risalit (~22.2 m), pale lead coping along the terrace roofs (~7.5 m and ~14.4 m), small dark roof vents/skylights along the ridge, and a white flagpole flying the Polish red-and-white flag centered on the central risalit.
- **`gielda`**: Patinated **green copper** hipped roofs (~18.6 m ridge) on the east and Elektoralna wings meeting the central cylindrical cream drum (`r = 12.1 m`), crowned by the **shallow ribbed green copper dome** (18.6..23.2 m, with 16 subtle radial standing-seam ribs) and a round lantern cap (`23.2..24.1 m`).

## 5. Colour and material

Sampled from daylight Street View (`pC5GFaOR3NFqZpZR6MH7XQ_h230.jpg`, `grFbfVH44MjqalfXbkRtXw_h248.jpg`, `5Cwh5h71fdYbhrsITQnaYA_h308.jpg`) and calmed to the art bible palette:
- **Wall**: pale warm ochre-cream plaster `#e6d8b8` (`BANK_WALL`, close to `PAL_CREAM_STONE`).
- **Accent**: crisp ivory-white columns, pilasters, cornices and trim `#f1ede3` (`BANK_COLUMN` / `PAL_WHITE_STONE`), warm limestone-sandstone rusticated bases `#d5c7a7` (`BANK_BASE` / `PAL_SANDSTONE`), patinated green copper roofs `#74a08d` (`BANK_ROOF` / `PAL_PATINA_COPPER`) on `ratusz` and `gielda`, dark grey sheet roof `#565c62` (`PAL_ROOF_DARK`) on `wojewodzki`.
- **Window frames & ironwork**: crisp white `#f2efe8` (`PAL_WHITE_STONE`) on `ratusz` and `wojewodzki` rectangular windows; dark oak-brown `#4e3629` (`PAL_OAK` darkened) on `wojewodzki` arched pavilion windows and `gielda` windows; black wrought iron `#2a2c2f` (`PAL_IRON`) on balustrades, French balconies and courtyard fence; dark navy-charcoal glass `#28323c` (`PAL_GLASS_DARK`).
- Materials: `M_STONE` (floodlit to `M_STONE_FLOOD` via `kit_flood(FLOOD_CREAM)`), `M_PANE` (with `kit_night("public_dark")`), `M_PAVILION` (warm arcade vault illumination). One shared city building surface, zero new materials or draw calls.

## 6. Ground

Columns, stylobates, and open arcade piers extend 0.5 m below local terrain height so nothing floats on the slight slope across Plac Bankowy. The courtyard of `ratusz` stays open to the square behind a low stone plinth with wrought-iron fence openings; colliders match the palace footprints, stylobates, and arcade pier lines without encroaching on the pavement or tram track.

## 7. Night and hours

Night check: refs/bankowy_wp/night/bankowy_night_3.jpg and refs/bankowy_wp/night/bankowy_night_4.jpg 2026-12-15 (Mapillary 2020-06-21 23:10 Warsaw time, showing the floodlit Ratusz colonnades, Wojewodzki's warm-lit ground arcades and floodlit cream walls, and dark upper office windows).
Family: floodlit stone
Profile: public_dark (government offices and bank halls empty after 19:00; upper windows stay dark while the monumental stonework and ground arcades carry the night silhouette)

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | all street-facing walls, colonnades, portico, rotunda drum and piers of `ratusz`, `wojewodzki`, `gielda` | warm cream | all night | `kit_flood(FLOOD_CREAM)` (and `FLOODLIT_SITES`) |
| lobby | inside the 17 ground-floor arcade vaults of `wojewodzki`, the 7+7+6 ground-floor arcade vaults of `gielda`, and the central portico ground arches of `ratusz` | warm amber `#e4c48a` | all night | `kit_open_arcade(..., warm_night := true)` (`M_PAVILION`) |

By day and in rain: morning sun lights the long east classical fronts in crisp cream-gold against the dark shadowed arcades and green copper roofs; at dusk the east facades turn warm amber while the dark tall arched windows mirror the sky; in rain at night the wet square asphalt and tramway carry long warm-cream streaks from the floodlit colonnades and glowing ground arcades.

## 8. Detail level and budget

L3 (hero west complex seen directly by the Plac Bankowy tram reel at 60–90 m and driving zoom at 40 m).
Per-site triangle budgets in `BUDGET` (`game/tools/check_mesh_quality.gd`), each within the L3 8,000 limit:
- `ratusz`: triangle budget 7000 (planned ~5,800 triangles)
- `wojewodzki`: triangle budget 5000 (planned ~3,800 triangles)
- `gielda`: triangle budget 5500 (planned ~4,400 triangles)

Acceptance shots:
- Reel frame: `--at=-1400,-1000 --yaw=90 --size=70 --pitch=-30` (from the east across Plac Bankowy)
- Driving zoom closeups & turntables: `tools/turntable.sh` and `tools/closeups.sh` for `ratusz`, `wojewodzki`, `gielda`.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| rat_main_mass | 3-storey prism + hip roof + chimneys | 78 x 17 m, eave 17.2 m, ridge 22.4 m | `ratusz` west block | M_STONE `BANK_WALL` / `BANK_ROOF` | 1 Ratusz |
| rat_wings_mass | 2 side wings + 2 lower front pavilions + copper hips | wings 28 x 12 m (15.4 m), pavs 22 x 10 m (11.6 m) | `ratusz` north & south wings | M_STONE `BANK_WALL` / `BANK_ROOF` | 1 Ratusz |
| rat_colonnades | 34 mapped Ionic columns + stylobates + entablatures + 2 roof trophies | r 0.7 m, 1.6..10.2 m, trophies 4.5 x 2.4 m | OSM column chains | M_STONE `BANK_COLUMN` / `BANK_BASE` | 1 Ratusz |
| rat_portico | 5-arch rusticated base + 6+2 giant Corinthian columns + triangular pediment + copper gable + flagpole | 19.5 x 6.2 m, base 6.6 m, cols 16.8 m, pediment 22.6 m | `ratusz` courtyard back | M_STONE `BANK_COLUMN` / `BANK_ROOF`, M_PAVILION | 1 Ratusz |
| rat_facades | `kit_tenement_window` (HOOD) + `kit_casements` (CROSS) + cornices + courtyard fence | 3 storeys, 5+5 main bays, 8+8 wing bays, 21 park bays | all `ratusz` faces | M_STONE `BANK_TRIM`, M_PANE `PAL_GLASS_DARK`, `PAL_IRON` | 1 Ratusz |
| woj_rear_slab | 3-storey + attic main slab + dark grey roof + vents | 80 x 14 m, eave 17.6 m, parapet 20.4 m, roof 21.4 m | `wojewodzki` rear body | M_STONE `BANK_WALL` / `PAL_ROOF_DARK` | 2 Wojewodzki |
| woj_risalit | central 3-storey risalit + attic + Polish flagpole | 20 x 7 m, parapet 21.8 m, pole 27 m | `wojewodzki` center | M_STONE `BANK_WALL` / `PAL_SIGNAL_RED` | 2 Wojewodzki |
| woj_arcade | `kit_open_arcade` 17 ground arches (`3+3+5+3+3`) with warm night vaults | 80 x 4.5 m, 0..6.6 m | `wojewodzki` east base | M_STONE `BANK_WALL`, M_PAVILION | 2 Wojewodzki |
| woj_pavilions | 3 projecting 2-storey pavilions (`3+5+3` `Head.ARCH_HOOD` windows) + `kit_attic` balustrades | 13 / 20 / 13 m wide, 6.6..15.0 m | `wojewodzki` east front | M_STONE `BANK_WALL`, M_PANE `PAL_GLASS_DARK` | 2 Wojewodzki |
| woj_facades | rear slab `7+5+7` east `kit_casements` + 21-bay west rear facade + cornices | 2nd & 3rd storeys east, 3 storeys west | `wojewodzki` east & west | M_STONE `BANK_TRIM`, M_PANE `PAL_GLASS_DARK` | 2 Wojewodzki |
| gie_east_wing | 2-storey wing + 7-bay rusticated `kit_open_arcade` + 7 `Head.ARCH_HOOD` windows + copper hip | 30 x 16 m, eave 14.4 m, ridge 18.6 m | `gielda` east front | M_STONE `BANK_WALL` / `BANK_ROOF`, M_PANE, M_PAVILION | 3 Giełda |
| gie_rotunda_corner | 8 rusticated ground piers + 7 upper open loggia arches + black iron balustrades + inner curved wall | r 15.8 m, 0..14.4 m | `gielda` SE corner | M_STONE `BANK_BASE` / `BANK_WALL`, `PAL_IRON`, M_PAVILION | 3 Giełda |
| gie_drum_dome | 32-sided drum with 16 round-arched windows + ribbed shallow green copper dome + lantern | r 12.1 m, drum 18.6 m, dome 23.2 m, lantern 24.1 m | `gielda` rotunda center | M_STONE `BANK_WALL` / `BANK_ROOF`, M_PANE | 3 Giełda |
| gie_south_wing | 2-storey Elektoralna wing: 6 rusticated `kit_open_arcade` + 5 blind arches + 6 `kit_french_balcony` + 5 casements + copper hip | 46 x 16 m, eave 14.4 m, ridge 18.6 m | `gielda` SW front | M_STONE `BANK_WALL` / `BANK_ROOF`, `PAL_IRON`, M_PANE | 3 Giełda |
| gie_court_faces | inner courtyard curved drum rear & 2-storey wing `kit_panes` | 2 storeys | `gielda` NW court | M_STONE `BANK_WALL`, M_PANE | 3 Giełda |
