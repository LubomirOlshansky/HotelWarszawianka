# Ludna 2 (mapped as GfK Polonia)

## 1. Identity

The office building on Ludna between Solec and Wioślarska has a long narrow plan, chamfered ends, alternating cool curtain glass and pale punched-window fields over a recessed dark base. The broad set-back penthouse shows above the flat roof. The OSM name is a tenant name. In-game lettering, if needed, uses “Sonda Sąsiedzka”. [Owner acquisition notice](https://euroholding.pl/bez-kategorii/zakup-biurowca-ludna-2/) · [Street photograph by Panek](https://commons.wikimedia.org/wiki/File:Ludna_2.jpg)

## 2. Massing

3D check: refs/gfk_polonia/3dtiles/gfk_polonia_top.png 2026-12-01

The supplied capture's source manifest records 2026-12-04.

Map survey uses `python3 -I tools/massing_parts.py 850,20,996,154 --heights`. Set the plan origin at the southwest corner (922.2, 114.7). The long axis follows (0.641, −0.768). Use the named outline as the replacement boundary. Keep the big end chamfers and the shallow inset on Ludna. Below the upper shaft the storefront base pulls in roughly a metre.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Ludna 2 shaft at 950, 104 | Named 33-point outline, 46 × 18 m, 742 m², h 34 m. LoD2 main deck around 35 m | Eight office rows plus lobby and dark base, approximately 9 × 3.7 m. Ends turn through flat chamfers and Ludna has one inset | match: retain the measured bulk at a 34.4 m eave, simplify small facade teeth |
| Recessed street base | Within named outline, fused into shaft in LoD2 | Dark curb-height plinth and recessed glazed ground level, set inward by about 1 m under the overhang | fixed: 4.0 m base with an inboard ring and an exposed soffit |
| Setback plant storey | LoD2 about 40 m over 466 m² | Broad grey rectangular lid with light walls, one low screened equipment bank and two square roof lights | match: inset plant room reaches 39.2 m across roughly two thirds of the roof area |
| Block at 860, 28 | h 34 m, 4,679 m², LoD2 bands at 5, 25, 34 and 41 m | Large curved white and glass office complex northwest of Ludna 2, over a lower podium | not ours: separate block west of the service passage |
| Part at 905, 95 | h 10.9 m, 152 m², LoD2 band invalid on the small footprint | Low pale building with a green hipped roof across the western service passage, about three storeys | not ours: small older house |
| Part at 894, 132 | h 3.6 m, 30 m², OSM only | Small ground structure past Solec, near the edge of the orbit views | not ours: opposite side of Solec |
| Part at 983, 118 | h 4.3 m, 554 m², LoD2 rises through 26 to 40 m | Long ribbon-window slab and tall blue-white end across Ludna | not ours: distinct offices across the street |
| Part at 986, 136 | h 17.5 m, 548 m², LoD2 at 23 and 25 m | Pale-pink five-storey tenement and its own court behind the slab | not ours: Solec 20A, across Ludna |

## 3. Facade

On Ludna the taller wall reads as two dark glass fields of six and eight modules, with a recessed pale strip of three smaller windows between them. Use `[1, 1, 1, 1, 1, 1, -0.35, 0.7, 0.7, 0.7, -0.35, 1, 1, 1, 1, 1, 1, 1, 1]` through the eight office rows. Use `kit_curtain` per glass field and `kit_casements` with `Bars.NONE` in the slot. The pale southwest chamfer has six square window axes `[1, 1, 1, 1, 1, 1]` with stone margins. The glass return toward Solec has eight narrow modules `[1, 1, 1, 1, 1, 1, 1, 1]` in one field. The Wioślarska end changes from a pale run `[1, 1, 1, 1, 1]` to two blue-grey fields, `[1, 1, 1, -0.32, 1, 1, 1]`, divided by a deep vertical pier. The sheltered northwest wall can use regular rows where the orbit view hides it. Use cool grey framing against blue-grey spandrels. Keep the recessed lower level dark, with broad doors and taller glazing than the office rows. Refer to the 040 and 310 views for the chamfer and the street rhythm. The 130 face runs into the neighbouring wall, so use the 060 and 120 orbits for this side.

## 4. Roof

The top view shows an almost full-length slate-grey deck with a clipped perimeter. A rectangular plant storey about 33 × 14 m dominates the middle. Its uniform grey flat lid has two pale raised square roof lights on opposite halves and smaller vent marks. Use one low secondary equipment bank near the Wioślarska end, in the open margin. Keep the shadow line between the tower eave and the main plant wall.

## 5. Colour and material

Use cool pale stone `#bac1bf` for the wall, deep blue-grey `#394955` as the accent on the glass fields and grey aluminium `#84928b` for frames. Use charcoal stone `#424649` at the base, a grey `#56595f` deck and a slightly lighter `#62656a` plant roof. Use M_STONE for opaque structure, M_PANE for vision glass and M_PAVILION in the lobby.

## 6. Ground

The chamfer at the corner of Solec gives the pavement more room. Put the service and lobby openings under the overhang on Ludna. Collision follows the recessed plinth. Set a small “Sonda Sąsiedzka” marker over the Ludna entry.

## 7. Night and hours

Night check: refs/gfk_polonia/night/gfk_polonia_night_1.jpg 2018-08-04

Family: office tower

Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | recessed Ludna entry by the southern chamfer | soft warm neutral | dusk to dawn | kit_lobby |
| edges | isolated entry fixture under the overhang | amber | dusk to dawn | short M_LAMP strip |
| letters | small tenant fascia beside the Ludna entry | soft warm white | dusk to late evening | emissive mesh lettering |

The entry fixture and letters share the steady lamp material. The letters need an hours-aware lamp material to switch off after late evening.

By day and in rain: Low sun warms the Solec chamfer and the Ludna glass goes slate blue. The night photo shows a mostly dark shaft with small warm lights at its base. Keep the wet reflection under the entry subdued and let street lighting dominate the roadway.

## 8. Detail level and budget

L2 triangle budget 2500. The pre-build estimate is 2232 triangles. Capture the top and orbit turntable at massing review and the four light conditions when the facade is built.

```sh
python3 -I tools/facade_budget.py curtain:5:85 casement:152 panes:50 shopfront:5 shade:7 lesenes:1:8 --base=280 --budget=2500
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| plinth | inset chamfered prism | 4.0 m high, inset by 0.9 m | street level | M_STONE charcoal | Shadow under the shaft |
| shaft | chamfered prism with shallow notch | 46 × 18 m, 34.4 m eave | between Solec and Wioślarska | M_STONE pale stone | Narrow office slab with clipped ends |
| plant | inset rectangular prism | 33 × 14 m, top at 39.2 m | centre of main flat deck | M_STONE grey metal and membrane | Broad stepped silhouette |
| roof_lights | two raised squares and a low bank | two 1.6 m squares and a 5 m bank | plant lid and Wioślarska roof margin | M_STONE aluminium and grey | Distinct squares above the flat roof |
| curtain | curtain panels, pale piers and punched windows | eight rows | Ludna and the end faces | M_STONE and M_PANE | Glass fields and light window strips |
| lobby | glass, lamp and door | one storey | Ludna corner | M_PAVILION and M_LAMP | Small lights beneath the overhang |
