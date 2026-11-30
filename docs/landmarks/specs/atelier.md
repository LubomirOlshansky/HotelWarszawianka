# Atelier Residence, Bagno 2/6 · atelier

## Identity

Fifteen-storey white residential grid with terracotta infill panels, three
stepped terrace stacks facing Grzybowska, a full-height Bagno range and a
narrow attached east core with continuous dark bands. The long pale mechanical
crown and the glazed commercial base are visible from opposite camera heights.

## Massing

3D check: refs/atelier/3dtiles/atelier_top.png 2026-11-30

Map source `python3 -I tools/massing_parts.py --heights -- -1311,-275,-1183,-150`.
The long axis runs ENE. Bagno runs along its south face, with the stepped
wings toward Grzybowska on the north. The recesses between the wings are
open at the top and above the low base. Street access and service courts ring
the block. The two low plots on the north edge of the review are separated from
Atelier by a driveway.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Named Atelier | 18 points, 89 × 46 m, 3,659 m², tag 27.4 m | Connected pale grid from the terrace sides up to a long tall Bagno range | fixed: split heights and keep the north recesses open above the base |
| Low deck | LoD2 13 m near (-1287, -219) | Dark terrace floors under the projecting wings | match: low common base at 13 m |
| North edge | LoD2 19 m near (-1275, -236) | Straight low stone frontage in front of the stacks | match: edge range rises to 19 m |
| Terrace blocks | LoD2 31 and 37 m | Three projecting residential groups with deeper lower tiers, railings and flat terraces | fixed: three stepped stacks at about 31 and 37 m, with open gaps |
| Tall Bagno range | LoD2 50, 54 and 55 m inside named outline | Full-length white two-storey grid, about 15 levels, under a pale set-back service crown | fixed: a long 50 m shaft and low crown up to 55.6 m |
| Attached east core (-1215, -229) | 14 points, 24 × 17 m, 326 m², tag 27.4 m, LoD2 55–57 m | Pale vertical core with ribbon glass explicitly joins the east end of the grid in h270 and h315 | match: claim the part separately and keep a 56.8 m screen |
| PAST-a (-1206, -255) | 54 m OSM, 26 × 21 m | Historic tall sandstone tower toward Zielna | not ours: the separate PAST-a landmark stands across the gap |
| Mała PAST-a (-1203, -233) | 31 m LoD2, 21 × 24 m | Pale historic frontage and low roof next to the core | not ours: Mała PAST-a |
| Part (-1191, -215) | 31 m LoD2, 18 × 18 m | Neighbouring lower roof at the end of Bagno | not ours: separate east annex |
| Slab (-1223, -179) | 49 m LoD2, 42 × 17 m | Freestanding estate slab across Bagno | not ours: existing street block |
| Slab (-1279, -165) | 49 m LoD2, 42 × 17 m | Second freestanding estate slab across Bagno | not ours: existing street block |
| Part (-1259, -269) | 17.5 m LoD2, 47 × 13 m | Low street frontage across the driveway from the terraces | not ours: separate Grzybowska-side block |
| Part (-1287, -255) | 14.2 m LoD2, 39 × 19 m | Separate low block farther along the driveway | not ours: separate Grzybowska-side block |
| Part (-1223, -196) | 4.3 m OSM, 9 × 4 m | Low entry at the east estate slab | not ours: small entrance against the separate estate slab |
| Part (-1227, -160) | 4.3 m OSM, 10 × 3 m | Low entry at the same estate slab | not ours: small entrance against the separate estate slab |
| Part (-1278, -180) | 4.3 m OSM, 9 × 4 m | Low entry at the west estate slab | not ours: small entrance against the separate estate slab |

## Facade

Bagno has broad paired residential openings framed by thick white bands at
every second floor. The main public range reads as about twelve large modules,
with retail groups separated by a lobby and piers. Most shop spans group as
`[1, 1, 1]`, with the entrance span widened to `[1, -0.65, 1.4, 1]`.
The upper Bagno range groups three openings per span with a narrow blind pier
in the east half, `[1, 1, -0.35, 1]`. A broad window and a narrow terracotta
panel alternate inside the white frame. Recessed balcony pairs are
legible behind dark blue-grey rails. The Grzybowska-side fronts repeat a three
bay rhythm `[1, 1, 1]` in each step. The background grid groups as
`[1, 1, 1, 1, 1, -0.35, 1, 1, 1, 1, 1, 1, 1]`. The loggias face the open
recesses between the projecting stacks.
The east core has long dark glass bands almost all the way up and a white
shaft on its outer edge. Its glazing separates visually from the white grid.

## Roof

The top view shows a pale flat roof, a long raised service strip with ribs in
its middle third, scattered silver plant and a brown paved strip toward Bagno.
The east core has its own compact plant screen. Three pairs of flat terrace
roofs step north of the shaft, with low light-grey coping and charcoal decks.

## Colour and material

The structural grid is warm white `#e4e4df`, with terracotta panels
`#b56554` and charcoal aluminium frames `#535c60`. Recesses and glazing
are deep blue-grey. The roof is light grey `#cbcdca`, and the lower terraces
are dark grey or worn warm paving. Use the shared stone, pane, lobby and
lamp codes.

## Ground

Full-height shops on Bagno, a canopy at the centre and pale columns in the
covered entrance band. Tabs of dark fascia separate the doors and glazing.
The north service drive stays open. Collision follows the solid podium,
clear of canopy and terraces.

## Night and hours

Night check: no night photo (the Warsaw Bagno searches only returned usable daylight exteriors), family default

Family: residential grid, screens and shop glass

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| stairwells | Narrow vertical bay by the east core | Warm white | all night | kit_crown_band in stair-sized segments |
| lobby | Bagno entrance and shop glazing | Warm white | all night for the entrance and display glass | kit_lobby and kit_shopfront |
| aviation | East core plant screen and Bagno crown plant above 55 m | Red | all night | kit_aviation |

By day and in rain: the Bagno grid and west end warm at low sun and the dark core reflects the cooler sky. Wet pavement picks up the Bagno entrance glazing.

## Detail level and budget

L2, budget **2,950 triangles**. The facade plan counts 2,654 with
`tools/facade_budget.py casement_dressed:32 casement:42 loggia:36 balcony_run:16 ribbon:30:3 panes:180 shopfront:14 canopy:2 shade:40 --base=430`.
Allow the rest for the crown equipment and glass-band structure. Review the
north and south orbits, the top and the driving zoom in all four hours.

## Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| base | stepped prism, kit_shopfront, kit_lobby and kit_canopy | 13–19 m | Bagno and north range | stone and M_PAVILION | shop podium |
| terrace | stepped prisms, kit_loggia and kit_balcony_run | 31 and 37 m | Grzybowska side | cream and charcoal | three terrace stacks |
| range | kit_rhythm, kit_casements, panes and loggias | 50 m | Bagno and north wall | warm white, terracotta and dark glass | residential grid |
| east | shaft and kit_ribbon | 55 m | attached east part | aluminium, grey glass | banded core |
| crown | setbacks, parapets and plant | 54–56.8 m | tall range and east core | pale grey and M_LAMP | skyline |
