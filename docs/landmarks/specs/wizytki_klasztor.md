# Klasztor Sióstr Wizytek (the Visitation Sisters' convent, Krakowskie Przedmieście 34): spec

**Refit 2026-12-17** (F: the UW north wings behind the church looked flat): colours, roofs, plinth, sill bands and ridge chimneys matched to Google 3D Tiles (Cesium ion, `refs/uw_north/3dtiles`: orange-red tile on every range, cream plaster, white chimney stacks along the ridges). **Provisional, no photo** (2026-11-15) for the window rows. Built from LoD2 and the OSM outline only: no photo shows the convent's outside walls, so the plaster, the roofs and the windows are defaults until one does (docs/QUESTIONS.md).

Site key `church_wizytki_klasztor` in `game/scripts/landmarks.gd` (`_find_churches` finds it by
the OSM outline under `at`, `_build_church` hands it to `_build_wizytki_klasztor`): the convent
behind the Visitationist church as one model that replaces the plain OpenStreetMap block
(building 12626). Its area is in `tools/bake_sectors.py` SITE_AREAS. Written 2026-11-15 from
GUGiK's LoD2 and the OSM outline only: no open street photo shows the convent (Mapillary and
Panoramax: 0 facing photos within 80 m; it stands behind the church and the garden wall; F's 12
Commons photos in refs/churches/wizytki_klasztor show the church front and the interiors, and
one room of the convent with the turning box, but no outside wall), so the
colours and the window rows are defaults, parked in docs/QUESTIONS.md until photos arrive.

## 1. Identity
1. A **closed ring of four two-storey ranges** round a courtyard, behind the church.
2. **Steep hipped tile roofs**, one per range, the long range along Karowa.

## 2. Massing

3D check: refs/uw_north/3dtiles/uw_north_top.png 2026-12-17 (ranges, heights and courtyard agree with the LoD2 volumes below; roof colour corrected).

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| West range by the church | OSM 12626, u 0..27, v 0..15.5; LoD2 ridge 14.5 m over g | two storeys, orange-red hipped tile roof, white chimney stacks along the ridge (uw_north h090, h270) | fixed: roof colour, plinth, sill bands, four chimneys |
| South range and its link | u -22..-8, v 14..45; ridge 14.5 m | two storeys, same roof, courtyard side (uw_north h270) | match (shape), colour fixed |
| Range on Karowa | u 15..27, v 0..52; ridge 14 m | long street range, red hipped roof (uw_north h090) | match (shape), colour fixed |
| Garden range over the escarpment | u -31..27, v 38..52; ridge 14.5 m | long two-storey range, red roof, five chimney stacks (uw_north top, h270) | fixed: five chimneys, roof colour |
| Courtyard | u -1..15, v 15.5..38, open | open yard with a tree, cream walls round it (uw_north top) | match |
| Wizytki church | OSM, separate site `wizytki` | baroque church with two towers and a green-copper helm | not ours: neighbouring site |
| Instytut Slawistyki wings and Auditorium Maximum | OSM, east of the convent | pale blocks with grey-blue zinc roofs | not ours: separate sites (UW campus stage 1b) |
Frame: origin (-444.1, -813.3), u along (-0.518, -0.856) to the north-west (u 27 is the range on
Karowa), v to the east-north-east, towards the escarpment. Heights over g (LoD2).

| Part | Plan (u, v) | Height over g |
| --- | --- | --- |
| walls | the outline (u -33..27, v -4..52) | eaves 8 |
| west range, by the church | u 0..27, v 0..15.5 | ridge 14.5 |
| its link south | u -14..0, v 6.6..14.4 | ridge 11.4 |
| south range | u -22..-8, v 14..45 | ridge 14.5 |
| range on Karowa | u 15..27, v 0..52 | ridge 14 |
| garden range | u -31..27, v 38..52 | ridge 14.5 |
| courtyard | u -1..15, v 15.5..38 | open; a flat cloister walk on its west side at the eaves |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| west | the church and Karowa lane (west range, range on Karowa) | 90 | refs/wizytki_klasztor/streetview/4tELdhluOpOqU2CaqKET3A_h090.jpg (the convent's roofs and walls over the garden, 2019-06; shape from 3D Tiles uw_north h090) | yes | cream plaster, two rows of windows, orange-red tile roof, white chimneys; sill bands under both rows |
| south | the garden wall side (south range) | 180 | none (private, behind the church garden wall; 3D Tiles uw_north h180) | no | same two window rows, plinth, cornice |
| east | the escarpment garden (garden range) | 270 | none (over the escarpment, no open photo; 3D Tiles uw_north h270) | no | long two-storey range with five chimney stacks |
| north | towards the cloister walk | 0 | none (enclosed, 3D Tiles uw_north h000) | no | plain two-storey wall, window rows as the others |
| courtyard | the inner yard | 0 | none (private; 3D Tiles uw_north top) | no | four inward-facing cream walls under the roof ring |

Two rows of plain windows (g+1.2, g+4.7) round every outer wall and round the courtyard; a white
cornice and plinth band. No door or portal is built (defaults: no photo).

## 4. The other sides
As section 3 on every side (defaults).

## 5. Roof
Hipped tile roofs (#9a5545, a default); the flat cloister walk darker.

## 6. Colour and material
| Part | Colour | Material |
| --- | --- | --- |
| Plaster | #e6dec9 (3D Tiles 2026-12-17) | M_STONE |
| Cornice, sill bands | #f2eee5 | M_STONE |
| Plinth | #b8b1a2 | M_STONE |
| Roofs | #9a5545 (a default) | M_STONE |
| Windows | PAL_GLASS_DARK | lit by chance at night (`_lit`) |

No new material, shader instruction or draw call.

## 7. Ground and night
The car is stopped by the outline (`_collide`). Card: "Klasztor Wizytek". No floodlights.

## 8. Detail level and budget
L1, triangle budget 1400 (2026-12-17: sill bands and chimneys; was 900, measured 644, `check_mesh_quality.gd`). Shots:
`tools/turntable.sh church_wizytki_klasztor`.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| walls | prism | the outline, 8 m | — | #e8dcc2 | courtyard cut out of the top |
| courtyard | inner walls | 16 x 22.5 m | the middle | #e8dcc2 | windows facing in |
| roofs | 5 hips | per range | over the ranges | #9a5545 | — |


## 7b. Night and hours
Night check: no night photo (Street View and Mapillary show the church front by night only, not the convent), family default.
Family: residential grid
Profile: flats_warm (the convent's cells lit sparingly, as the Reformati friary)

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | - | - | - | window panes lit by chance (`_lit`), no floodlight |

By day and in rain: the orange tile catches the low sun over the church's garden; in rain at night the wet cobbles of Karowa reflect only a few lit cells.
