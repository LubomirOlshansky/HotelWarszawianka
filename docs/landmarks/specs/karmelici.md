# Kościół Karmelitów (Carmelite church): spec

Site key `karmelici` in `game/scripts/landmarks/churches.gd` (`_build_karmelici`, with SKINS entry `"model": true` in `game/scripts/landmarks/shared.gd` so the full model replaces LoD2). First spec written 2026-11-02 from `refs/krakowskie/` (photos 24–25, GUGiK orthophoto `ortho_n.jpg`, report `docs/landmarks/photo-reports/krakowskie.md`). Refitted 2026-12-11 as a whole building from the Google 3D Tiles orbit and face views (`refs/karmelici/3dtiles/karmelici_h000..h300.png`, `karmelici_face000/090/180.png`, local reference only) and GUGiK LoD2 heights: the approved lower front is kept unchanged, the crown (attic, solid sculpture groups, big green copper globe/cupola on its drum with gilt finial, flanking lantern turrets) is rebuilt, and the cruciform nave, side aisles, transept, chancel, green copper roof and facade-kit side windows replace the broken LoD2 kept skin.

## 1. Identity

Kościół Wniebowzięcia NMP i św. Józefa (Fontana and Szreger, 1761–1781): a two-storey Baroque-Classicist sandstone facade facing Krakowskie Przedmieście (west) over a paved forecourt, backed by a cruciform three-aisled basilica under a bright verdigris green copper roof. Defining features:
1. **Lower front (kept)**: two pairs of engaged Tuscan columns flanking the big round-headed portal, outer pilasters, side doors and windows, ochre plinth and three steps, heavy straight entablature.
2. **Upper temple front & crown**: balustraded balcony, four free-standing Corinthian columns framing a grand arched window and two statue niches, overhanging cornice, stepped attic with four solid sculptural groups, crowned by the iconic **big green copper globe/cupola** on its waisted drum with a gilt orb-and-cross finial, flanked by **two lantern turrets** with bold round openings and curved green copper bell caps.
3. **Cruciform basilica & green copper roof**: three-aisled nave with tall round-headed clerestory and aisle windows between pilasters, full-height crossing transept with Baroque stepped gables, deep chancel and flanking east wings, all under a bright patina-green copper cruciform gable and lean-to roof.

## 2. Massing

Frame: origin `(-598.9, -1042.4)` at the front's north end, `+u` south-southeast along the front `(0.507, 0.862)` (`0..26 m`, centre `m = 13.0`), `+v` west-southwest out of the front towards Krakowskie Przedmieście, `-v` east-northeast into the church (`0..-53.4 m`). Ground datum `g` at the front steps (`~7.0 m` in map coords; all walls extend to `g - 1.0`).

- **Lower front (kept)** & narthex back-block: `u 0..26 m`, `v -5.8..+1.3 m`, plinth to `1.0 m`, wall to `9.2 m`, entablature to `10.3 m`.
- **Upper temple front**: `u 5.2..20.8 m` (`15.6 m` wide), wall recessed at `v -5.8..-0.4 m` behind balcony (`v +1.1 m`) and Corinthian columns (`v +0.55 m`), entablature to `18.15 m`, projecting cornice to `18.65 m`.
- **Crown**: stepped attic `u 6.8..19.2 m` (`18.65..21.55 m`) with cheek wings (`u 5.1..6.8`, `19.2..20.9`, to `20.1 m`), four solid sculptural groups (`20.1..22.05 m` outer, `21.55..23.6 m` inner), sloped copper attic cap (`21.55..22.15 m`), pedestal & waisted drum (`21.55..23.2 m`), big bulbous green copper globe (`r 1.95 m`, `23.2..27.0 m`), gilt orb and cross finial (`27.0..28.8 m`).
- **Lantern turrets**: at `u m ± 10.6` (`2.4`, `23.6`), `v -1.3`, plinth `10.3..11.15 m`, square drum `3.5 x 3.3 m` (`11.15..15.1 m`), cornice `15.1..15.65 m`, curved green copper bell cap (`15.65..17.95 m`), gilt orb and finial (`17.95..18.95 m`).
- **Nave & chancel hall**: `u 6.2..19.8 m` (`13.6 m` wide), `v -53.4..-5.6 m`, eaves cornice at `17.0..17.7 m`, steep cruciform copper gable roof rising `6.8 m` (`44°`) to ridge `24.5 m`.
- **Side aisles** (`v -26.2..-5.6 m`) & **flanking east wings** (`v -53.4..-39.8 m`): `u 0.8..6.2 m` north, `u 19.8..25.4/25.8 m` south, eaves cornice `9.0..9.5 m`, green copper lean-to roofs up to `11.6 m`.
- **Transept arms**: `v -39.8..-26.2 m`, `u 0.6..6.2 m` north and `u 19.8..25.8 m` south, full height to eaves `17.7 m`, copper cross-ridge at `24.5 m`, Baroque stepped gables to `24.9 m`.

3D check: refs/krakowskie/ortho_n.jpg 2026-12-11 (no 3D view top render in refs/karmelici/3dtiles/; shape verified volume by volume against refs/karmelici/3dtiles/karmelici_h000..h300.png, face000/090/180.png and GUGiK LoD2).

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| west front & crown | Kościół Wniebowzięcia NMP (OSM h 14.0 m, 54 x 27 m, 1300 m2; LoD2 had 28 m twin towers & 21 m beige spikes) | two-storey sandstone front (`10.3 / 18.65 m`), stepped attic with solid sculpture groups, big green copper globe cupola above roof ridge, two lantern turrets with round openings and green caps | fixed: kept lower front, rebuilt upper front/crown/globe/turrets, replaced LoD2 via SKINS `model: true` |
| three-aisled nave | part of church outline (`v -26.2..-5.6 m`, 25.4 m wide); LoD2 rendered beige roof & 4-storey hotel windows | central clerestory (`13.6 m` wide, eaves `17.7 m`, green copper gable ridge `24.5 m`) over lower north/south aisles (`9.5 m` eaves, green lean-to roofs) with 3 arched window bays | fixed: modelled full nave, aisles, copper roofs and facade-kit arched windows |
| cruciform transept | part of church outline (`v -39.8..-26.2 m`, `25.2 m` wide) | full-height cross arms flush with aisles, crossing copper roof at same `24.5 m` ridge, Baroque stepped gables north and south | fixed: modelled full-height transept arms, 45-degree crossing valleys and stepped gables |
| chancel & east wings | part of church outline (`v -53.4..-39.8 m`, `25 m` wide) | full-height chancel under continuing copper ridge (`24.5 m`) with east gable, flanked by low 2-storey wings under green copper lean-to roofs | fixed: modelled chancel, east gable and flanking low wings |
| south forecourt building | part at -607, -1008 (h 14.2 m, 26 x 9 m) | 3-storey grey-roofed wing south of forecourt | not ours: Pałac Prezydencki / seminary wing south of forecourt (kept on map) |
| south courtyard annex | part at -591, -998 (h 7.6 m, 97 x 12 m) | long low grey-roofed wing along south alley | not ours: Pałac Prezydencki north courtyard annex (kept on map) |
| east/north seminary complex | part at -537, -1037 (h 14.0 m, 73 x 25 m) | seminary/monastery wings north-east and behind chancel | not ours: adjoining Wyższe Metropolitalne Seminarium Duchowne (kept on map) |

## 3. Facade, base to top

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| west | Krakowskie Przedmieście and paved forecourt | 270 | refs/krakowskie/24.jpg, refs/krakowskie/25.jpg | yes | two-storey sandstone front: lower engaged Tuscan pairs, pilasters, three arched doors, two windows, steps; upper balustraded balcony, four Corinthian columns, grand arched window, two statue niches, stepped attic with four sculpture groups, big green copper globe cupola with gilt finial, two lantern turrets with round openings and green caps |
| south | alley beside Pałac Prezydencki north wing | 0 | none (no street-level photo of south alley in refs/; read from refs/karmelici/3dtiles/karmelici_h000.png, h300.png, face000.png) | no | 3-bay nave clerestory and 3-bay aisle with tall round-headed windows between pilasters, full-height transept with large central arched window and Baroque stepped gable with two attic windows, 2-bay chancel and east wing |
| north | narrow lane behind Mickiewicz square trees | 180 | none (no street-level photo of north lane in refs/; read from refs/karmelici/3dtiles/karmelici_h120.png, h180.png, face180.png) | no | symmetrical 3-bay nave clerestory and 3-bay aisle with tall round-headed windows between pilasters, full-height transept with large central arched window and stepped gable, 2-bay chancel and east wing |
| east | seminary courtyard | 90 | none (closed courtyard, no street-level photo; read from refs/karmelici/3dtiles/karmelici_h240.png, h300.png) | no | chancel end wall with tall central round-headed window between corner lesenes, stepped gable, flanking low east sacristy wings |

- **West lower storey (kept)**: ochre plinth (`0..1.0 m`) and three steps; paired engaged Tuscan columns (`r 0.42 m`) at `m ± 2.4, ±3.9`, pilasters at `±8.4, ±12.4`; central portal (`3.0 x 5.4 m`, round-headed dark wood), side doors (`1.7 m`), upper outer windows (`1.4 m`); entablature (`9.2..10.3 m`).
- **West upper storey**: balustraded balcony (`10.3..11.35 m`), four free-standing Corinthian columns (`kit_column Order.CORINTHIAN`, `r 0.42 m`, `v +0.55 m`) at `m ± 1.9, ±5.4`, corner pilasters at `±7.45`, recessed grand arched window (`2.64 m` wide, surround + iron cross bars), two arched statue niches (`±3.65`) with solid figures, entablature and bold overhanging cornice (`17.4..18.65 m`).
- **West crown**: stepped sandstone attic (`18.65..21.55 m`) with four pilaster piers, central framed panel, side cheek wings (`18.65..20.1 m`), four broad stacked-frustum sculpture groups (`_karm_group`), sloped copper attic cap, square pedestal, waisted drum, big 10-sided bulbous green copper globe (`r 1.95 m`, to `27.0 m`), gilt orb and cross finial (`28.8 m`); flanking lantern turrets (`m ± 10.6`) with round dark openings in trim rings on front, outer side and back, curved 3-tier green bell caps and gilt finials (`18.95 m`).
- **Side walls (facade kit)**:
  - Nave clerestory (south & north): 3 bays of `kit_tenement_window(..., Head.ARCH, PAL_GLASS_DARK, Bars.CROSS)` (`1.9 x 3.85 m`, sill `12.2 m`) framed by 4 `kit_pilaster` piers (`11.6..17.0 m`).
  - Side aisles (south & north): 3 bays of `kit_tenement_window(..., Head.ARCH, PAL_GLASS_DARK, Bars.CROSS)` (`1.8 x 3.6 m`, sill `4.0 m`) framed by 4 `kit_lesenes` (`1.0..9.0 m`).
  - Transept ends (south & north): 1 central grand `kit_tenement_window(..., Head.ARCH, Bars.GRID)` (`2.7 x 4.55 m`, sill `10.6 m`), belt course `kit_ledge`, corner `kit_lesenes`, and 2 small `kit_casement` attic windows in the Baroque stepped gable (`kit_pediment` cap).
  - Chancel & flanking east wings: 2 bays per side of `kit_tenement_window(..., Head.ARCH, Bars.MULLION)` between 3 `kit_lesenes`; east chancel end wall has 1 central tall arched window between corner `kit_lesenes`.

## 4. Roof

Counted from `refs/krakowskie/ortho_n.jpg` and `refs/karmelici/3dtiles/karmelici_h000..h300.png`: bright verdigris patina green copper (`#6b9e8a`) on the watertight 45-degree cruciform gable roof over nave, crossing transept and chancel (eaves `17.7 m`, ridge `24.5 m`), the four lean-to aisle/sacristy roofs (`9.5..11.6 m`), and the sloped attic cap (`21.55..22.15 m`); deeper patina green copper (`#5e9e8a`) on the central bulbous globe/cupola (`22.35..27.0 m`) and the two flanking turret bell caps (`15.65..17.95 m`); gilt orb-and-cross finials (`#c9a24a`).

## 5. Colour and material

Three clearly separated groups: warm sandstone/cream plaster walls (`#c9b78c` front / `#d8cdb2` nave & transepts, crisp `#ede5d2` side trim), verdigris patina green copper roof & cupola (`#6b9e8a` / `#5e9e8a`), and dark iron frames / oak doors (`#2a2c2f` / `#323a40` / `#4a3328`).

| Part | Colour | Material code |
| --- | --- | --- |
| West front sandstone walls | #c9b78c | M_STONE |
| Nave, aisle, transept, chancel plaster | #d8cdb2 | M_STONE |
| Plinth, steps, niche shadow | #b39a62 | M_STONE |
| Front columns, entablature, statues | #d8c9a2 | M_STONE |
| Side pilasters, cornices, window surrounds | #ede5d2 | M_STONE |
| Cruciform & lean-to copper roofs | #6b9e8a | M_STONE |
| Globe cupola & lantern turret caps | #5e9e8a | M_STONE |
| Gilt orbs & cross finials | #c9a24a | M_STONE |
| Doors | #4a3328 | M_STONE |
| Side & transept window panes | #323a40 (`PAL_GLASS_DARK`) | M_PANE (`public_dark`) |
| Window frames & mullions | #2a2c2f (`PAL_IRON`) | M_STONE |

No new material or draw call.

## 6. Ground

The paved forecourt with parking belongs to the map. The car stops at the front steps (`_collide(_rect(m, 1.5, 4.4, 1.0))`) and the church's mapped outline (`_collide(site["zone"][0])`). Landmark card "Kościół Karmelitów".

## 7. Night and hours

Night check: no night photo (only daytime 3D Tiles renders in refs/karmelici/3dtiles/), family default.
Family: floodlit stone
Profile: public_dark (nave, clerestory and transept windows stay dark at night; the monument's identity comes from the warm cream facade floodlight)

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | west sandstone front and church walls from ground up | warm cream | dusk to 01:00 | FLOODLIT_SITES (M_STONE_FLOOD / kit_flood(FLOOD_CREAM)) |

By day and in rain: low western afternoon sun turns the two-storey sandstone front and gilt finial warm gold against the cool patina-green copper roof; at night the wet forecourt carries the cream floodlight wash from the paired columns and steps.

## 8. Detail level and budget

L2, triangle budget 3000 (raised from 1300 on the 2026-12-11 refit because the model now replaces the entire LoD2 church body, roof, transepts and side facades in addition to the west front; built 2867 triangles, `check_mesh_quality.gd`). Shots: `tools/turntable.sh karmelici` and `tools/closeups.sh karmelici`.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| lower front | boxes, 4 Tuscan columns, 4 pilasters, 3 doors, 2 windows, 3 steps | 26 x 2.8 x 10.3 m | v -2.5..+1.3, y 0..10.3 | M_STONE #c9b78c / #d8c9a2 / #4a3328 | kept lower sandstone front |
| narthex | 3 stacked boxes | 26 x 3.3 x 10.3 m | v -5.8..-2.5, y -1..10.3 | M_STONE #c9b78c / #d8c9a2 | front-to-nave bridge |
| upper front | box, balustrade, 4 `kit_column` CORINTHIAN, arched window, 2 niches + figures, overhanging cornice | 15.6 x 6.2 x 8.35 m | u 5.2..20.8, y 10.3..18.65 | M_STONE #c9b78c / #d8c9a2 | upper temple front |
| attic | stepped box, 4 pilasters, tablet, cornice, cheek wings, copper cap, 4 `_karm_group` masses | 12.4 x 6.0 x 3.5 m | u 5.1..20.9, y 18.65..23.6 | M_STONE #c9b78c / #d8c9a2 / #6b9e8a | attic & solid sculpture groups |
| globe cupola | pedestal, waisted drum, 10-sided 5-tier bulb, gilt orb & cross | r 1.95 m, h 7.25 m | u 13.0, v -1.1, y 21.55..28.8 | M_STONE #5e9e8a / #c9a24a | green copper globe & finial |
| lantern turrets | 2 x plinth, square drum, 3 round openings, cornice, 8-sided bell cap, gilt orb & finial | 3.5 x 3.3 x 8.65 m | u m ± 10.6, v -1.3, y 10.3..18.95 | M_STONE #c9b78c / #5e9e8a / #c9a24a | flanking lantern turrets |
| nave & chancel | box, eaves cornices | 13.6 x 47.8 x 17.7 m | u 6.2..19.8, v -53.4..-5.6 | M_STONE #d8cdb2 / #ede5d2 | central basilica hall |
| transept | 2 full-height arms, 3 Baroque stepped gables (`kit_pediment`, `kit_casement`) | 25.2 x 13.6 x 24.9 m | u 0.6..25.8, v -39.8..-26.2 | M_STONE #d8cdb2 / #ede5d2 | cruciform transept & gables |
| aisles & east wings | 4 low boxes, cornices, 4 copper lean-to roofs | 5.4..6.0 x 20.6 / 13.6 x 11.6 m | north/south of nave & chancel | M_STONE #d8cdb2 / #6b9e8a | side aisles & sacristies |
| cruciform roof | 8 planar quads forming 45-degree crossing valleys + front gable | hw 7.05 m, eaves 17.7, ridge 24.5 m | over nave, transept, chancel | M_STONE #6b9e8a | verdigris green copper roof |
| side facades | 23 `kit_tenement_window` ARCH, 8 `kit_pilaster`, 24 `kit_lesenes`, 2 `kit_ledge` | bays 3+3 nave/aisle, 2+2 chancel/wing, 1 transept/east | south, north, east walls | M_STONE #ede5d2 / M_PANE #323a40 | round-headed windows between pilasters |
