# Mazowiecki Instytut Kultury

## 1. Identity

Elektoralna 12 is the former Holy Spirit Hospital's neorenaissance street pavilion, designed by Józef Orłowski. The institute occupies the pale, symmetrical two-tier range with a four-column entrance terrace, a low triangular fronton, a long green-grey hipped roof and a round-ended auditorium behind. The 2018 restoration raised the old roof ridge and retained the flat auditorium roof and entrance terrace. [Institute history](https://www.mik.waw.pl/o-instytucie/historia/) · [Restoration](https://www.mik.waw.pl/inwestycja/)

## 2. Massing

The named ring is the replacement boundary. The street front runs 48.7 m from (−1779.6, −719.3) along (0.8643, −0.5030). The main range is 15 m deep. Local positive depth faces the street. The institute's tender puts the restored ridge at 16.42 m. Two exterior levels at the institutional 3.7 m allowance give 7.4 m before the tall historic storeys, base and cornice extend the apparent wall to about 11 m. The low rear auditorium has one visible tall level and a flat roof at about 6.8 m. [Institute building programme, pp. 8 and 54](https://www.mik.waw.pl/bip/wp-content/uploads/stories/przetargi/2016/dai-26-1-2016-mik-542-2016/TOM_III_PFU.pdf)

3D check: refs/mik/3dtiles/mik_top.png 2026-12-01

Map survey `python3 -I tools/massing_parts.py -1810,-785,-1710,-698 --heights`. Capture dates are recorded in the local SOURCES.md.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Elektoralna main range | Named 35-point outline, 49 × 33 m envelope, 928 m² overall. h 7.6 m. LoD2 roof bands average 14 m over 440 m² and 16 m over 310 m² | Two tall pale street tiers under a 49 × 15 m green-grey hip. The central four bays project shallowly and end in a street-facing triangular rooflet | fixed: 10.9 m eaves, restored 16.42 m ridge and a 0.6 m central projection with its gable |
| Entry portico and terrace | Main ring has a shallow 12 m central step. The full terrace projection is absent | Flat pale stone terrace directly above the four supports and below the upper windows. It projects about 3.8 m from the central wall | fixed: open four-support mass with an 11.5 m wide terrace at 5.8 m |
| Rear auditorium | Curved portion of the named outline, low LoD2 band near 8 m | Single tall level, about 20 m along the back and 9.7 m deep. Pale curve, dark flat cap and thin pale rim. The main upper floor remains exposed above it | fixed: separate 6.8 m flat-roofed volume with a curved back |
| Rear neck | 5.2 × 7.2 m narrow tail of the same named outline | Low pale link with a dark roof between the auditorium and the bright-green roof behind it | match: 4.0 m high. Stop at the school edge |
| Apartments at −1721, −717 | h 10.9 m, 597 m², LoD2 roof about 14 m | Long pale range under grey metal across Elektoralna, three visible rows with a pitched roof | not ours: across Elektoralna |
| School part at −1737, −761 | h 7.6 m, 64 m², LoD2 roof about 12 m | Green-roofed shoulder continuing the east school wing | not ours: east school return |
| School at −1785, −772 | h 7.6 m, 2,394 m², LoD2 levels about 11 and 14 m | Three-level pale school ranges around the yard, conspicuous bright green roofs | not ours: the school behind the institute, including the central green-roofed range |
| Part at −1720, −741 | h 4.3 m, 59 m², OSM only | Low street edge structure at the east end beyond the trees | not ours: east of the institute |
| Part at −1776, −777 | h 4.3 m, 131 m², LoD2 ground band | Low strip along the school courtyard, mostly shaded in the orbits | not ours: school grounds |
| Part at −1786, −703 | h 4.3 m, 63 m², OSM only | Small low structure across the street, partly hidden under trees | not ours: south side of Elektoralna |
| Part at −1789, −770 | h 4.3 m, 138 m², OSM only | Low strip under the trees beside the central school range | not ours: school grounds |

## 3. Facade

The institute guide's front illustration counts four upper openings on each outer wing and four in the projecting centre. Use three `kit_rhythm` groups, one per wall plane, each with `[-0.35, 1, 1, 1, 1, -0.35]`. The negative end bays keep the sash surrounds inside the stone margins of each group. Each outer wing repeats its four openings below. Use three shaded ground openings under the portico, with the double timber door in the middle. Place upper sills near 6.7 m and lower sills near 1.6 m. Use cross-bar tall casements, a stone hood on the upper openings and a horizontal shadow at the storey break. Each short end has two tall openings per tier, with a broad blind margin. On the rear, use plain panes for the upper row and unlit panes in the flanks below. Use dressed casements around the curved auditorium, following the rhythm in the north oblique. [Institute photo and visitor guide](https://www.mik.waw.pl/wp-content/uploads/2026/04/Przedprzewodnik-po-Mazowieckim-Instytucie-Kultury-dla-dzieci-1.pdf) · [Mapillary entrance](https://www.mapillary.com/app/?pKey=849794762583254)

## 4. Roof

In `refs/mik/3dtiles/mik_top.png`, the four main slopes share a long ridge, with a small central gable toward Elektoralna. The rear slope has four clearly readable pale rooflights with a few dark or pale vent boxes between them. Trees occlude parts of the street slope. The auditorium has a graphite flat roof inside a pale curved rim. The neck is a separate lower flat roof. The pale terrace above the entrance has a raised stone edge.

## 5. Colour and material

Use ivory plaster `#e1dfd5` for walls, warm grey stone `#aaa291` for the accent, and near-white `#f7f5ef` for window frames. Use muted blue-grey `#66747f` for glass and dark brown for the entry doors. The main metal roof is green-grey `#6b7776`, the auditorium membrane is graphite `#464951`, and the portico terrace is warm stone `#9b9081`. Use M_STONE for the shells, M_PANE for windows and M_PAVILION for entry glass.

## 6. Ground

The portico shelters the shallow broad stone steps and dark timber doors. Keep the flanking pavement open. In the facade pass add four pale columns, the terrace edge, and an unlit `DOM KULTURY` plaque without the institute's logo.

## 7. Night and hours

Night check: no night photo (the observatory shows coloured event lighting and the image host blocks the local download), family default

Family: floodlit stone

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | Elektoralna portico and central stonework | subdued warm cream | all night | kit_flood(FLOOD_CREAM), on the entrance treatment |
| lobby | recessed glass behind the portico | warm amber | dusk to late evening | kit_lobby with closes enabled |
| lobby | porch lanterns beside the doors | warm ivory | all night | short M_LAMP strips in lantern housings |

By day and in rain: Oblique afternoon light warms the west return and the cream terrace. Shaded glazing reflects a cool sky. Wet paving catches the porch lamps as small warm pools, followed by the dimmer wash on the entry wall.

The observatory's gallery shows a magenta and blue event scene. The lighting plan uses the public-building default for ordinary nights. [Observatory gallery](https://www.mazowieckieobserwatorium.pl/o-nas/kontakt.html)

## 8. Detail level and budget

L2 triangle budget 1550, rounded from 1394 before modeling. Base allowance includes the shell, roof, portico columns and terrace, vents and lighting details. Use the turntable and reference sheet for the shape review, then closeups from all four sides by day, dusk, night and late night for the facade review.

```sh
python3 -I tools/facade_budget.py tenement_window:30 casement_dressed:12 panes:14 shade:10 lesenes:1:10 gateway:1 --base=570 --budget=1550
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| range | stepped prism and hip | 48.7 × 15 m, 10.9 m eaves and 16.42 m ridge | along Elektoralna | M_STONE ivory plaster and green-grey metal | elongated two-tier pavilion |
| fronton | shallow gable | 12 m wide, 2.2 m rise | centre of street roof slope | M_STONE ivory and green-grey metal | low triangular silhouette |
| portico | open columned terrace, four Tuscan supports and shallow steps | 11.5 × 3.8 m terrace at 5.8 m | centre of Elektoralna wall | M_STONE pale stone | open entry loggia |
| hall | rounded prism and low parapet | 20 × 9.7 m at 6.8 m | rear centre | M_STONE plaster and graphite membrane | curved auditorium |
| neck | lowered flat prism | 5.2 × 7.2 m at 4.0 m | rear yard between hall and school | M_STONE plaster and graphite | narrow service link |
| openings | kit_tenement_window, kit_casements, kit_panes and kit_gateway | two street tiers | wings, centre and hall | M_STONE and M_PANE | grouped tall sashes and shaded entrance |
| entrance_lights | kit_lobby, kit_flood and M_LAMP strips | doorway and porch lantern pair | under the terrace and on the central stonework | scheduled M_PANE, floodlit M_STONE and M_LAMP | legible evening entrance |
