# Pałac Lubomirskich

## 1. Identity

The free-standing palace at Plac Żelaznej Bramy 10 closes the west end of
the Saxon Axis. It has a long pale three-tier body beneath a low green
hip, a flat-topped eastern portico with two open levels, and shallow
rounded projections between the portico and the end bays. The building
was turned to face the garden axis in 1970.
[National Digital Archives](https://www.szukajwarchiwach.gov.pl/jednostka/-/jednostka/5914686/obiekty/462111)
[Street-level front photo](https://commons.wikimedia.org/wiki/File:Pa%C5%82ac_Lubomirskich_w_Warszawie_2018b.jpg)

## 2. Massing

3D check: refs/palac_lubomirskich/3dtiles/palac_lubomirskich_top.png 2026-12-01

The capture manifest dates the files December 5. Survey
`python3 -I tools/massing_parts.py -1610,-675,-1460,-550 --heights`.
Use the named outline for replacement. The plan origin is (−1535, −602)
with the long axis (0.241, 0.9705) toward the southern end. Three tiers
including the short attic read as about 11 m at 3.7 m per tier. The tall
principal floor and the wall above the attic bring the eave to 13.0 m.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Palace body at −1543, −599 | 65 × 16 m, h 17.5 m, LoD2 broad 16 m roof band | Three pale tiers, two end hips on one green ridge and a shallow central step on the west | fixed: 13.0 m eave, 16.8 m ridge and 2.5 m west recess |
| South front projection at −1530, −584 | 12 × 3 m, h 14.5 m, 30 m² | Low rounded projection on the east face under green metal at the main eave | fixed: close the two small chamfers under a shallow green roof |
| North front projection at −1539, −622 | 12 × 3 m, h 14.5 m, 27 m² | Similar rounded projection on the other side of the portico | fixed: close the two small chamfers under a shallow green roof |
| Portico cap at −1533, −603 | 29 × 6 m, h 14.5 m, mh 13.5 m | Dark flat rectangle standing forward of the green pitch | match: flat cap at 14.5 m, drawn as a 1 m deep stone slab |
| Portico deck at −1531, −604 | 29 × 6 m, h 5.5 m, mh 5.3 m | Dark horizontal division above the arcades | match: 5.5 m deck top |
| Column at −1528, −590 | h 14 m, mh 5.5 m | South end of upper colonnade | differs: open beneath the cap in Phase 1, column in Phase 2 |
| Column at −1528, −593 | h 14 m, mh 5.5 m | Second upper column from south | differs: upper colonnade belongs to Phase 2 |
| Column at −1529, −596 | h 14 m, mh 5.5 m | Third upper column from south | differs: upper colonnade belongs to Phase 2 |
| Column at −1530, −599 | h 14 m, mh 5.5 m | Fourth upper column from south | differs: upper colonnade belongs to Phase 2 |
| Column at −1530, −602 | h 14 m, mh 5.5 m | Fifth upper column from south | differs: upper colonnade belongs to Phase 2 |
| Column at −1531, −605 | h 14 m, mh 5.5 m | Sixth upper column from south | differs: upper colonnade belongs to Phase 2 |
| Column at −1532, −608 | h 14 m, mh 5.5 m | Seventh upper column from south | differs: upper colonnade belongs to Phase 2 |
| Column at −1533, −611 | h 14 m, mh 5.5 m | Eighth upper column from south | differs: upper colonnade belongs to Phase 2 |
| Column at −1533, −614 | h 14 m, mh 5.5 m | Ninth upper column from south | differs: upper colonnade belongs to Phase 2 |
| Column at −1534, −617 | h 14 m, mh 5.5 m | North end of upper colonnade | differs: open beneath the cap in Phase 1, column in Phase 2 |
| Pier at −1527, −590 | h 5.4 m, from grade | South end of lower arcade | differs: arcade belongs to Phase 2 |
| Pier at −1528, −593 | h 5.4 m, from grade | Second lower pier from south | differs: arcade belongs to Phase 2 |
| Pier at −1529, −596 | h 5.4 m, from grade | Third lower pier from south | differs: arcade belongs to Phase 2 |
| Pier at −1530, −599 | h 5.4 m, from grade | Fourth lower pier from south | differs: arcade belongs to Phase 2 |
| Pier at −1530, −602 | h 5.4 m, from grade | Fifth lower pier from south | differs: arcade belongs to Phase 2 |
| Pier at −1531, −605 | h 5.4 m, from grade | Sixth lower pier from south | differs: arcade belongs to Phase 2 |
| Pier at −1532, −608 | h 5.4 m, from grade | Seventh lower pier from south | differs: arcade belongs to Phase 2 |
| Pier at −1532, −611 | h 5.4 m, from grade | Eighth lower pier from south | differs: arcade belongs to Phase 2 |
| Pier at −1533, −614 | h 5.4 m, from grade | Ninth lower pier from south | differs: arcade belongs to Phase 2 |
| Pier at −1534, −617 | h 5.4 m, from grade | North end of lower arcade | differs: arcade belongs to Phase 2 |
| Roof stacks | Main outline only | Short staggered dark stacks on the green faces | fixed: six main stack masses, with smaller vents reserved for roof detail |
| Northwest housing at −1596, −661 | 53 × 35 m, h 20.8 m, LoD2 16–23 m | Yellow street block across Ptasia | not ours: separate housing on Ptasia |
| Northwest infill at −1562, −668 | 18 × 12 m, h 7.6 m, LoD2 9 m | Low flat-roof infill between housing fronts | not ours: separate street building |
| Northeast booth at −1526, −635 | 3 × 2 m, h 3 m | Minor ground structure near street and parking | not ours: separate booth outside the palace outline |
| West booth at −1606, −613 | 3 × 2 m, h 2.6 m | Small roof beside the car park | not ours: separate guard booth |
| Kościuszko monument at −1468, −619 | 7 × 8 m, h 4 m OSM shell | Pedestal and statue on the axis east of the forecourt | not ours: existing monument site |
| Market hall and high slabs | Outlines beyond the survey | Brick market west and tall flat-roof housing south | not ours: separate hall and estate models |

## 3. Facade

East front, south to north. Six wing axes on each side, each with a
slightly wider curved return group. Use `[0.9, 1, 1, 1, 1.1, 1.1]`,
nine arcade openings at equal 3.1 m centres, then the mirrored wing list.
The dominant principal windows have alternating `Head.GABLE` and
`Head.HOOD` around white cross-bar sashes. The small attic has plain
casements. Ten pale columns stand over the lower arcade, with deep
shade behind them.

The arcade uses the shared open spandrel primitive with solid stone
piers. The nine openings reveal the shaded rear wall and the central
door. Upper columns use `kit_colonnade` with Corinthian capitals.

The west elevation has six axes, a seven-axis centre and six axes
(`[1, 1, 1, 1, 1, 1]`, `[1, 1, 1, 1, 1, 1, 1]`, then six again).
The north end has five axes with the centre entry slightly wider
(`[1, 1, 1.15, 1, 1]`). Use the same five-axis end rhythm at the
tree-screened south end as seen in the south orbit. Dress the principal
floor and use plain sash glazing on the attic and screened returns.

## 4. Roof

The top view shows a pale green standing-seam hip aligned with the
65 m body, a shallow central west step, and two narrow swept skirts
toward the forecourt. The east portico has a grey flat top between the
green skirts. Finish the roof in Phase 2 with eight small groups of
stacks distributed over the hip, including a taller pair near the ends.

## 5. Colour and material

Warm ivory wall `#dcd5c7`, shadowed grey-beige accent `#93877b`, and
pale sash frame `#faf7ee`. Use desaturated blue-green copper
`#89a996` and slate `#62646a` for the two roof materials. Use M_STONE
for walls and roofs, M_PANE for sash and M_PAVILION for door glazing.

## 6. Ground

Keep the forecourt and Ptasia clear. Wall collision follows the main body
and its two rounded returns. The portico's sheltered platform and steps
sit within the east footprint. The future arcade and columns carry
collision only at their solid feet. Keep the gallery open behind the columns.

## 7. Night and hours

Night check: no night photo (an event gallery shows temporary lighting in its search preview, but the image host was blocked and normal lighting hours could not be confirmed), family default

Family: floodlit stone

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | east portico stone and its returns | warm cream | dusk to dawn | kit_flood(FLOOD_CREAM) |
| lobby | centre door behind the lower arcade | muted amber | dusk to dawn | kit_lobby |

By day and in rain: Low morning light reaches the east arcade. Wet paving catches the doorway amber and a softer reflection of the washed stone.

## 8. Detail level and budget

L2 triangle budget 2950. Pre-build estimate 2672 including the shell,
columns, light elements and roof allowance. Review the top and orbit
pairs in Phase 1 and the four lighting rows in Phase 2.

```sh
python3 -I tools/facade_budget.py tenement_window:34 casement_dressed:80 panes:62 arcade:1:9 shade:12 chimney:8 --base=730 --budget=2950
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| body | stepped prism | 65 × 16 m, eave 13.0 m | detached palace | M_STONE ivory | Long three-tier body and rear setback |
| hip | shallow pitched roof | ridge at 16.8 m | over body | M_STONE copper green | Green ridge and end hips |
| returns | two swept prismatic wings | 12 × 3 m each | east sides of portico | M_STONE ivory and copper green | Rounded foot and shallow roofs |
| deck | suspended flat slabs | 29 × 6 m, heights 5.5 and 14.5 m | east centre | M_STONE ivory and slate | Deep open two-tier portico |
| columns | kit_colonnade CORINTHIAN, solid piers and open spandrels | ten columns over nine openings | east centre | M_STONE limestone | The shadowed palace entrance |
| walls | kit_tenement_window, kit_casements and kit_shade | three differentiated window tiers | end bays and west face | M_PANE and M_STONE | Principal windows and small attic |
| stacks | kit_chimney | eight short groups | across the hip | M_STONE muted slate | Low roof punctuation |
| lighting | kit_flood and kit_lobby | one portal and portico zone | east face | M_STONE and M_PAVILION | Warm entry and stone wash |
