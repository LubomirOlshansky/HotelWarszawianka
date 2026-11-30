# Radisson Collection Hotel, Grzybowska 24 · radisson_coll

## Identity

A long green-grey glass hotel front on Grzybowska, a green glazed roof strip, and
a round-ended plant drum over the east crosswing. The charcoal entrance surround,
thin canopy and white **Radysław Collection** letters identify it at street level.

## Massing

3D check: refs/radisson_coll/3dtiles/radisson_coll_top.png 2026-11-30

Map source `python3 -I tools/massing_parts.py --heights -- -1805,-330,-1685,-249`.
The long axis heads ENE. Grzybowska is on the south side. From the top the
low service deck is open to the north-west between the range and the tower.
There is no enclosed courtyard.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Named hotel | 20 points, 76 × 48 m, 2,372 m², tag 37.3 m | Roughly nine guest floors over the tall base, rear crosswing and a higher roof drum | fixed: divide the outline into the street range, east crosswing, west link and low service deck |
| Street range | LoD2 36–37 m bands along the southern edge | Full-height glazed frontage and a long green strip behind a slim parapet | match: main facade to 35.8 m, strip crest 37.4 m |
| East crosswing | LoD2 33 m on the north side of the hotel | Pale punched-window block below the dark mechanical crown | match: 33 m, with small setbacks at the back and east |
| East crown | LoD2 40 m band, east half | D-shaped drum with a flat west wall, rounded east nose and exposed plant | fixed: faceted arc to 40.2 m and compact rooftop equipment |
| West link | Named outline meets PZU at its west end | Slim silver-grey end piece between the glass face and the tower | fixed: model the hotel side as a 31.5 m narrow link |
| Low deck | LoD2 12 m around (-1749, -297) | Dark flat service roof behind the range, edged by a pale parapet | match: 11.8 m |
| Part (-1781, -264) | 106 m LoD2, 19 × 19 m, raised part | Piece of the tall tower | not ours: PZU Tower has its own tower treatment |
| Part (-1790, -285) | 97 m OSM, 37 × 25 m, roof bands 89–97 m | Curved tower crown and shaft | not ours: PZU Tower has its own tower treatment |
| Part (-1784, -266) | 92 m LoD2, 25 × 39 m, raised part | Taller rear tower and lower podium shoulder | not ours: PZU Tower has its own tower treatment |
| Part (-1792, -289) | 17.5 m OSM, 55 × 40 m | Continuous foot to the western tower plot | not ours: PZU podium |
| Part (-1777, -308) | 2.6 m OSM, 2 × 2 m | Tiny detached service object beyond hotel outline | not ours: existing map object |

## Facade

Grzybowska, west to east in the plan, has a pale link, a tall charcoal lobby
zone, eight closely spaced strips of guest-room glass and a silver-grey end
pier. The glass grid reads as paired panes with warm infill fins. The regular
main strip repeats 22 room bays in three runs with a short seam between
them. Its `kit_rhythm` lists are `[1, 1, 1, 1]`,
`[1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1]` and `[1, 1, 1, 1]`.
The compact end and return rhythm is `[-0.5, 1, 1, 1, -0.5]`. At the pavement,
glazing continues past the entrance toward the east, with the dark letter
panel between the entrance and the restaurant glass. The north elevations have
small rectangular openings in about nine rows, grouped around the crosswing
with an intervening solid pier. Match the plan depth changes at the corner.

## Roof

The top view shows a light-grey perimeter and a long shallow two-plane green
glazed strip across the southern range. The east crown has a lighter rim,
a green central deck and small grey banks of equipment around it. The 12 m
deck carries a low silver coping. The podium away to the west belongs to PZU.

## Colour and material

Wall is pale silver limestone `#c6c8c3`, green-grey glazing `#82aaa4` with
muted copper infill `#bba090`, and the fine frame is light aluminium
`#b8c8c5`. Dark charcoal `#383c40` anchors the door and dark plant drum.
The main roof margin is grey `#c4c7c6`, with muted green `#65a182` on the
glazed strip. Mesh surfaces use the city's stone, pane, glass-roof and lobby
codes.

## Ground

Wide glass vestibule under a shallow dark metal canopy. A warm strip runs
at the canopy edge. The name is beside the entrance on the charcoal panel.
The pavement and approach are already on the map. The collision follows the
solid ground perimeter, leaving the canopy overhang open.

## Night and hours

Night check: no night photo (hotel exterior images surfaced in search but the photo hosts blocked downloads, and Mapillary night frames miss the hotel), family default

Family: neon and letters, screens and shop glass

Profile: hotel_grid

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| letters | Charcoal panel near the Grzybowska vestibule | Warm white | all night | shared glyphs in M_LAMP |
| lobby | Vestibule and adjoining glazed base | Warm amber-white | all night | kit_lobby |
| edges | Outer edge of the entrance canopy | Warm white | all night | kit_edge_line |

By day and in rain: the southwest end catches the low sun and the Grzybowska glass picks up the sky. The canopy and lobby form the brightest streaks at the curb in rain.

## Detail level and budget

L2, budget **2,800 triangles**. The lean facade plan counts 2,554 with
`tools/facade_budget.py curtain:3:82 ribbon:23:9 casement_dressed:42 casement:25 panes:132 shopfront:10 canopy:2 shade:32 --base=440`.
The base allowance covers the shell, roof, plant and light strips. Review the
top and low orbit, then the four driving sides in all four hours.

## Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| shell | stepped prisms | 76 × 48 m map dimensions | Grzybowska and east crosswing | silver limestone, M_STONE | long hotel |
| link | slim prism and kit_ribbon | 31.5 m | hotel side of the PZU join | aluminium and hotel glass | west step |
| screen | kit_rhythm, kit_curtain and kit_ribbon | eight strips | south face | green-grey pane, aluminium and copper | room grid |
| returns | kit_panes and kit_casements | nine rows | back and east | M_PANE, pale stone | punched windows |
| base | kit_lobby, kit_canopy, kit_shopfront | tall base | Grzybowska | charcoal and warm glass | hotel entrance |
| crown | curved prism, roof equipment, green strip | 40.2 m highest roof | east and main range | grey, green and dark aluminium | hotel roof |
