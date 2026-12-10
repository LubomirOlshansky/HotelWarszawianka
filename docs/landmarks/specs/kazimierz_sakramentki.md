# Kościół św. Kazimierza i klasztor Sakramentek

## 1. Identity

Tylman van Gameren's church of 1688–92 stands at Rynek Nowego Miasta 2.
Four pedimented arms leave the octagonal crossing legible from above.
A tall white drum, green copper dome and narrow lantern rise behind the
square entrance. The attached convent's white walls and red tile enclose
gardens behind and south of the church.
[Archdiocese](https://archwwa.pl/miejsca/kosciol-pw-sw-kazimierza-krolewicza/)
· [Heritage inventory](https://zabytek.pl/pl/obiekty/srodmiescie-zespol-klasztorny-sakramentek)

## 2. Massing

Use the named church outline for the 24 × 23 m Greek cross. From the
crossing at (−1035.8, −2123.4), the axis toward the convent runs along
(0.935, −0.355). Set the four arm eaves at 11.2 m, the upper drum
spring at 21.4 m. The reviewer asked for a taller dome and lantern.
Use an 11.6 m copper rise and a tall octagonal lantern up to 37.8 m.
The cap and cross take the silhouette to 40.4 m. The church is a single
tall order below the drum, so heights follow its proportions and the
LoD2 envelope. Keep the convent's two open courts inside its mapped
outer perimeter. Two convent storeys at about 3.2 m plus their higher
ground floor and pitched roof give eaves around 9.3–10.4 m.

3D check: refs/kazimierz_sakramentki/3dtiles/kazimierz_sakramentki_top.png 2026-12-04

Read the wide block top and four orbits in `refs/kazimierz_sakramentki/block/3dtiles/`
for the convent. Map survey uses
`python3 -I tools/massing_parts.py -1056,-2153,-950,-2056 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Octagonal crossing and drum at −1036, −2123 | 151 m², h 17.5 m, LoD2 roof bands 23–28 m | White crossing rises above the arms, with a shallow setback below the top drum | fixed: carry the two white drum stages to 21.4 m |
| Copper dome | Included in the 17.5 m crossing tag | Broad octagonal shoulders turn inward into the narrow crown | fixed: green dome rises 11.6 m above the drum for the signed silhouette |
| Lantern | 7 m² octagon, h 20.3 m | Tall, narrow white octagon | fixed: clear octagonal shaft from 33.0 to 37.8 m |
| Lantern cap | Degenerate eight-point part at h 21.3 m | Short green polygonal cap flares below the finial | fixed: small cap to 39.22 m |
| Cross | Degenerate four-point part at h 21.8 m | Slender finial above the cap, intermittently resolved in the views | fixed: slim cross to 40.4 m |
| Market west arm at −1044, −2119 | 57 m², h 11.2 m, LoD2 roof at 14–16 m | Tall entrance wall under a green gable | fixed: keep mapped projection and the 11.2 m eave, add pitched copper |
| North arm at −1039, −2131 | 47 m², h 11.2 m | Short projecting arm and green gable against the north range | fixed: keep mapped arm and add pitched copper |
| South arm at −1033, −2114 | 48 m², h 11.2 m | Short arm, green gable over the forecourt | fixed: keep mapped arm and add pitched copper |
| East arm at −1027, −2126 | 66 m², h 11.2 m | Green ridge between crossing and darker link roof | fixed: continue the fourth roof out to the lower link |
| North convent range at −1031, −2135 | 127 m², h 14 m, LoD2 roof mainly 9–10 m in this outline | Low pale range with red-brown hipped roof beside the north arm | fixed: two levels, 8.3 m eave and 12.3 m red hip |
| East church link at −1020, −2128 | 84 m², h 6.6 m, LoD2 roof bands 9 m and 14–16 m | Narrow pale range under a lower grey-blue roof behind the east arm | fixed: 7.9 m eave and 10.7 m grey hip |
| North rear return at −1022, −2142 | 93 m², h 6.6 m, LoD2 low service run | Tree-filtered low return east of the north range | differs: use a 3.5 m service volume based on the low run, with the roof largely hidden in the capture |
| Convent crosswalk at −1008, −2115 | 135 m² L-shaped outline, h 14 m, no credible upper roof band | Short grey covered connection across the court behind a row of trees | fixed: use a low 3.2 m link with grey roof |
| Convent south shoulder | Part of the Klasztor Sióstr Sakramentek outline, h 10.9 m | White two-storey range touches the church at the south shoulder, narrow red hip | fixed: 9.2 m eave and 13.4 m ridge |
| Convent square range | Same outline, 22 corners and 2212 m² overall, LoD2 roof bands 11–16 m | Two white floors and roof rooms face the square under a long red hip | fixed: 10.3 m eave with 15.6 m ridge and a clear recess at the church |
| Convent cross range | Same outline, interior court edges require a split | Long red roof closes the south side of the garden and meets the square and river ranges | fixed: 9.5 m eave and 14.1 m ridge across the court |
| Convent river range | Same outline, separate eastern LoD2 run | Long two-storey bar with a lower east ground datum, red tile and hipped ends | fixed: 8.7 m eave and 13.7 m ridge on the church datum |
| Outbuilding at −1002, −2151 | 89 m², h 6.6 m | Low separate structure in the grounds beyond the north return | not ours: detached garden structure |
| Outbuilding at −966, −2101 | 42 m², h 4.3 m | Small roof outside the east wall | not ours: detached east outbuilding |
| South building at −1004, −2067 | 368 m², h 14.2 m | Independent long tile roof across Piesza | not ours: neighbouring range across the lane |
| South return at −986, −2056 | 357 m², h 14.2 m | Taller red-tiled wing beyond Piesza | not ours: neighbouring return |

## 3. Facade

Each arm end has one dominant centre bay flanked by solid
pilasters. Use the rhythm `[-0.65, 1.7, -0.65]` on each. The market
entrance has a timber gate in a stone
arch, a window above, and a tympanum at the green roof line. Use
`kit_gateway`, `kit_tenement_window` with `Head.ARCH` where the visible
stone surround warrants it, `kit_lesenes` on the flat pilasters and
`kit_shade` under the arm eaves. Use a single centre window on each
side arm's end and slimmer openings on its returns. Keep the shallow
east arm partly blind against the grey link. Give the four principal
drum faces one opening each on both drum stages, with the diagonal
faces reading as solid in the lower stage. Keep the four tall lantern
openings dark, narrow and single.

The convent elevations have two principal rows. Use mullions on
the square-facing sash and simple framed glazing on the distant
river and south ranges. The square range's fourth bay has a gate
at ground level. The garden returns use regular two-storey panes.

| Convent elevation | `kit_rhythm` |
| --- | --- |
| Square range | `[1, 1, 1, 1.1, 1, 1, 1]` |
| Shoulder beside the church | `[1, 1, 1.15, 1]` |
| North range | `[1, 1.15, 1]` |
| South cross range | `[1, 1, 1, 1, -0.55, 1, 1, 1, 1]` |
| River range | `[1, 1, 1, 1, 1, 1, -0.55, 1, 1, 1, 1, 1, 1, 1]` |

## 4. Roof

The close top shows four green gables radiating around a much broader
eight-sided dome. Green copper darkens on the lantern cap. The wider
top shows the red hips on the north range, south shoulder and the three
convent ranges. Use a low grey covered crosswalk and a separate grey
hip behind the east church arm. Leave both garden openings clear.
Set eight chimney stacks on the ridges and eight tile dormers on
the outward slopes of the square and river ranges.

## 5. Colour and material

Church walls are white lime plaster `#f4f4ef`, with weathered stone
`#b3ad9e` and deep grey-brown frames `#55514c`. Use pale convent
plaster `#ddd3bb`, red-brown tile `#a35a49` and pale patinated
copper `#a1c8b8`, a little darker on the small lantern cap. Use shared M_STONE for
those surfaces and M_PANE for glass in the facade pass.

## 6. Ground

Keep the entrance aligned to the west arm and the shallow stairs
inside the square frontage. The grade falls toward the eastern garden.
Put collision on the church outline and the exposed convent outer and
courtyard walls, leaving the open gardens and the paths outside clear.

## 7. Night and hours

Night check: no night photo (the night photo listings were found but their image hosts denied download), family default

Family: floodlit stone

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | square arm and white drum above it | cream | dusk to dawn | kit_flood(FLOOD_CREAM) |

By day and in rain: Low west sun warms the square arm and copper shoulder. In rain the wet square carries a cool sheen below the cream wash on the entrance.

## 8. Detail level and budget

L2 triangle budget 1600. Pre-build estimate 1442, including 510
triangles allowed for massing. Review the top and orbit turntable
before the day and night facade sheets.

```sh
python3 -I tools/facade_budget.py casement_dressed:47 casement:18 panes:34 gateway:1 lesenes:5:4 shade:22 chimney:8 --base=510 --budget=1600
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| arms | Greek-cross prism and four gables | 24 × 23 m, 11.2 m eaves | named church outline | M_STONE lime and copper | Four distinct projecting arms |
| crown | stepped octagonal drum, curved dome and lantern | 13 m across, 40.4 m to cross | crossing | M_STONE plaster, copper and metal | Broad green dome topped by tall white lantern |
| convent | joined hipped ranges and covered crosswalk | up to 56 × 76 m, maximum 15.6 m ridge | east and south of church | M_STONE plaster, tile and grey roof | Open gardens inside the convent perimeter |
| bays | kit_casement, kit_tenement_window and kit_lesenes | four church arms and two convent levels | street and courtyard | M_PANE glass and M_STONE jambs | Baroque centre bays and smaller convent sash |
| entry | kit_gateway and low stone steps | one central arch | market west arm | M_STONE weathered stone and timber | Entrance on the square axis |
