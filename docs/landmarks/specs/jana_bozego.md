# Kościół św. Jana Bożego

## 1. Identity

The Bonifratrzy church at Bonifraterska 12 dates to 1726–28 and was rebuilt after the Second World War. From the street, its white classicist front rises between two low tiled ranges. A long green nave roof and a single ridge lantern distinguish it from the flat-roof housing behind it. [Archdiocese of Warsaw](https://archwwa.pl/miejsca/kosciol-ojcow-bonifratrow-pw-sw-jana-bozego/)

## 2. Massing

Use the named church outline at (−1596, −2155) and the two attached Bonifraterska ranges. Set the nave axis to (0.853, −0.523), from the street into the block. Heights below are above local ground. The church has a tall single nave, so the eaves and ridge use the roof levels and facade proportions. The domestic ranges have two visible storeys, about 6.4 m before the raised base and eaves.

3D check: refs/jana_bozego/3dtiles/jana_bozego_top.png 2026-12-04

Map survey used `python3 -I tools/massing_parts.py --heights -- -1660,-2204,-1540,-2099`, plus a separate check of the named convent around (−1383, −2160).

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Church, central nave | Named 16-corner outline, 653 m², 23 × 29 m, OSM 14 m. Principal LoD2 roof band about 16 m, ridge about 18 m | Single tall cream nave with a green gable running northeast, a triangular street face, and a recessed plain rear gable | fixed: draw the high nave separately, 13.7 m at eaves and 18.1 m at ridge |
| Street shoulders | Left and right steps in the church outline | Two narrow three-tier shoulder blocks around the main doorway axis, with pale green caps below the nave peak | fixed: two shallow shoulders at 11.4 m eaves and 13.2 m cap |
| Low church body | Same named outline, broad lower LoD2 band near 8 m | Continuous green low roof around both sides and across the rear, with two smaller opening tiers visible at the back | fixed: low wrap at 7.5 m eaves and 10.7 m ridge, with the tall rear gable set in from it |
| Ridge lantern | Within the named outline, no separate mapped part | Single slender lantern over the street end of the nave, with a compact dark copper bell cap | fixed: copper lantern and cap to 25.1 m |
| North street wing at −1606, −2165 | Unnamed 17 × 7 m, 117 m², OSM 14 m. LoD2 roof bands about 8–10 m | Two storeys of cream wall and a long terracotta hip, flush with the church's shoulder | fixed: wing at 7.5 m eaves and 10.1 m ridge |
| South street wing at −1588, −2135 | Unnamed 14 × 8 m, 100 m², OSM 6.6 m. Separate LoD2 run, ridge about 9.8 m above its own foot | Two storeys with a matching terracotta hip, shorter than the north wing | fixed: wing at 7.2 m eaves and 9.7 m ridge |
| −1597, −2192 | 593 m², OSM 17.5 m, LoD2 about 17–18 m | Larger flat-roof residential range beyond the courtyard trees | not ours: north housing |
| −1542, −2198 | 599 m², OSM 14 m, LoD2 principally 20–23 m | Taller tiled residential group beyond the north-east edge of the courtyard | not ours: housing beyond the church block |
| −1562, −2138 | 637 m², OSM 14 m, LoD2 about 17–18 m | Flat grey roof over the angular apartment range behind and south of the church | not ours: apartment range |
| −1551, −2111 | 666 m², OSM 14 m, no LoD2 | Long off-axis frontage at the south edge of the survey | not ours: separate residential range |
| −1566, −2177 | 27 m², OSM 3.5 m, no LoD2 | Small yard feature partly lost under foliage | not ours: detached yard feature |
| −1565, −2163 | 27 m², OSM garage 3 m, no LoD2 | Low yard structure behind the church, with a road gap | not ours: detached garage |
| Konwent Zakonu Bonifratrów, −1383, −2160 | Named 67 × 41 m outline, LoD2 bands about 17–21 m | Beyond the available church views and over 200 m away across Dolańskiego, on the Sapieżyńska frontage | not ours: separate block. The attached Bonifraterska wings provide the local complex massing |

## 3. Facade

Use three church axes on Bonifraterska, `kit_rhythm [0.7, 2.2, 0.7]`.
The square timber portal and tall choir window share the wide centre.
Four giant pilasters stand between and outside the central fields, on
a low stone base. A shadowed entablature carries the large triangular
pediment, with a pale working clock picked out against its tympanum.
The two shoulders have stacked openings, with shorter openings below
the middle course and tall openings above. [Bonifraterska walking guide](https://tyflomapy.pl/TRASA_nr_8_e7a.html)

From the north wing's outer end toward the church use five axes
`[1.08, 0.93, 1.13, 1.0, 0.85]`. From the church toward the south
wing's outer end use four `[1.05, 1.04, 0.92, 1.0]`. Each wing has
two rows of cream cross-bar casements, with pale sills and a darker
base line. The short outer returns each have one dressed axis. From each
long nave flank use three tall upper openings `[1, 1, 1]`. The
rear gable has a single round vent. Plain paired tiers on the low
wrap and the wings' rear faces follow the courtyard views. The bay
counts come from `jana_bozego_h060.png` and `jana_bozego_face058.png`.

## 4. Roof

In `jana_bozego_top.png` and the orbits, the green nave has a single long ridge, full gables and a compact lantern at its Bonifraterska end. The low roof wraps the broad sides and rear in green metal. Its rear hip runs across the width below the back gable. The two independent red clay hips run parallel to Bonifraterska. The north wing shows two pale ridge stacks and the south one visible pale stack. Set the three pale stacks just off the hip ridges.

## 5. Colour and material

Use warm white front plaster `#eee9de`, weathered sandstone accent
`#aea18e`, and aged painted timber frames `#cdc4aa`. The flanks and
rear are muted cream `#e0d2b6`. The low wings are beige `#c2b393`
with lighter frames `#f3ead7`. Main and low roofs use oxidized
copper `#78918a`. The octagonal lantern is grey-green `#526d64`
with a darker cap `#465955`. The two wing roofs use terracotta
`#a76150`. Use M_STONE for plaster and roof faces and M_PANE for
glazing.

## 6. Ground

Run solid collision around the church and wing footprints. The wall feet go just below local grade. A shallow entrance step and the entry cross are visible in the forecourt. Keep the Bonifraterska pavement and its parked-car lane clear.

## 7. Night and hours

Night check: no night photo (church name, Bonifraterska address and illumination searches returned daytime exteriors), family default

Family: floodlit stone

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | church's Bonifraterska face and two shoulder returns | warm cream | dusk to dawn | kit_flood(FLOOD_CREAM) |
| crown | clock face in the Bonifraterska pediment | warm ivory | dusk to dawn | _dial (M_DIAL) |

By day and in rain: Late sun warms the Bonifraterska plaster and catches the copper edges. Wet asphalt and paving pick up the street-lamp reflections below the cream facade wash.

## 8. Detail level and budget

L2 triangle budget 1250. The Phase 2 estimate is 1150 triangles,
including the envelope, pilasters, pediment, clock, plinths, steps
and forecourt cross. The Phase 1 budget limit governs both passes.

```sh
python3 -I tools/facade_budget.py casement_dressed:34 panes:28 tenement_window:3 gateway:1 shade:14 chimney:3 --base=550 --budget=1250
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| nave | rectangular prism and full gable | about 22 × 11 m, 18.1 m ridge | centre, street to court | M_STONE ivory and copper | Long raised roof and Baroque street silhouette |
| low church | wide prism and hip | about 22 × 23 m, 10.7 m ridge | flanks and east end | M_STONE plaster and copper | Low wrap below the rear gable |
| shoulders | two short prisms and hipped caps | about 7 × 3 m each to 13.2 m | either side of the street gable | M_STONE plaster and copper | Narrow wings beside the tall front |
| lantern | faceted drum and bell cap | about 3 m across, 25.1 m peak | near the front of the ridge | M_STONE patinated copper | Single raised crown |
| street wings | two hipped masonry ranges | 17 × 7 m and 14 × 7.5 m | along Bonifraterska | M_STONE plaster and tile | Lower warm roofs flanking the church |
| front order | kit_pilaster, kit_cornice, kit_pediment and dial | four giant pilasters and a 1.28 m dial | Bonifraterska gable | M_STONE and M_DIAL | White pediment and clock above the choir window |
| openings | kit_gateway, kit_tenement_window and kit_casements | three church axes and nine street wing axes | Bonifraterska | M_STONE and M_PANE | Tall church centre and low domestic rhythm |
