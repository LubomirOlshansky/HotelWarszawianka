# Pałac Branickich · Nowy Świat

## Identity

The peach ashlar base and cream upper order turn from eight Smolna bays into eleven courtyard axes. A shallow silver hip follows the L. One low pavilion stands at either end of the open yard. Short arched walls link both pavilions to the main block, with a three-arch entrance terrace behind them. The Nowy Świat 18/20 address identifies this palace. [National Heritage Institute photographs](https://zabytek.pl/pl/obiekty/g-51061)

## Massing

3D check: refs/aleje_rondo/3dtiles/aleje_rondo_top.png 2026-12-13

The h000, h045, h180 and h225 orbits show the height changes at each join. The Aleje west top confirms the lane to Indigo. The dedicated Branicki orbit folder was empty when the work started. The long main wing is 35.6 m by 13.3 m, with a roughly 16 m by 13.7 m return. The main eaves are 12.45 m and the ridge 15.20 m. Each pavilion and gate starts at its own terrain height.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Palace at −221, 162 | 693 m², OSM 10.9 m, LoD2 rises to 14–16 m | Three levels including short attic windows. Long courtyard front and shorter Smolna wing meet in one silver hip | fixed: squared structural L, shared ridge and valley |
| South pavilion at −247, 188 | 165 m², OSM 7.6 m, LoD2 9–10 m | Two levels under an independent hip at the Smolna corner | fixed: independent 7.5 m eaves, 9.55 m ridge |
| North pavilion at −251, 149 | 421 m², OSM 7.6 m, LoD2 9–10 m | Two levels, red upper panels, silver hip and a short rear arm | fixed: separate hips over the principal pavilion and its rear arm |
| Smolna and north gateways | No separate outlines | Short masonry links with a round open arch in each | fixed: add solid piers and arched soffits with an open throat |
| Courtyard terrace | Small entrance projection in main outline | Three arches support a balustraded terrace on the central three axes | fixed: open terrace with steps and doors at the rear |
| Western courtyard | Unbuilt | One continuous yard between the pavilions, open west of the main block | match |
| No. 20 at −249, 138 | 95 m², OSM 7.6 m, LoD2 9–10 m | Small adjoining roof on its own parcel north of the palace pavilion | not ours: retains its own run |
| Nowy Świat north of No. 20 at −263, 134 and −271, 121 | 300 and 166 m² in the wider sample | Attached street block beyond the pavilion | not ours: both remain map buildings |
| Indigo at −191, 144 | 1,190 m² mapped | Taller mansard across the lane with pale ornamental walls | not ours: separate model on its own parcel |
| Small part at −176, 203 | 12 m², OSM 4.3 m | Beyond the garden and away from the palace | not ours: outside the palace site |

## Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| West | Nowy Świat and courtyard | 270 | refs/branicki/street/map_1008032228429586.jpg, refs/aleje_rondo/3dtiles/aleje_rondo_h045.png | yes | Eleven palace axes with tall hooded windows and small attic casements. Three arches below the central terrace. Three bays at the south pavilion's west end and five along the north pavilion street run. |
| South | Smolna | 0 | refs/branicki/street/map_2456769474835747.jpg, refs/sv_smolna/streetview/-0c8SoJQrUkkSrb0sNPgTA_h270.jpg, refs/branicki/street/map_1008032228429586.jpg | yes | Eight palace axes framed by two quoins. Five lower pavilion axes, grey foot, peach courses, cream order and one round arch between volumes. |
| East | Lane toward Indigo | 90 | refs/branicki/street/map_1381605207114945.jpg, refs/branicki/streetview/dgdnzfKnlYaMBY4Ajutkbw_h268.jpg | no | Two street-end axes and two quoins, with a service court and simple smaller openings on the inside faces. |
| North | Private rear and service court | 180 | none (rear wall visible only from the area orbit) | no | The h180 and h225 orbits show a predominantly blind end wall and a low arched link. No additional north-end fenestration. |

The counted `kit_rhythm` lists for the main block are south `[1,1,1,1,1,1,1,1]`, west `[1,1,1,1,1,1,1,1,1,1,1]`, and east street return `[1,1]`. White crossbars mark the ground and principal casements. Attic lights have a central mullion. The south pavilion has five Smolna axes and three on Nowy Świat. Its yard face also has five axes. The north pavilion has five street and five yard axes, with red plaster panels between the upper openings. The photographed corner strips are rusticated quoins. The street elevations have no balconies.

## Roof

The area top and orbits show a shallow silver hip along the two main legs with a valley inside the turn. Three low main stacks and five inset dark rooflights sit on the inside slopes. Two small stacks sit on each detached pavilion and one sits on the north arm. The gate caps and stone entrance terrace are flat.

## Colour and material

Cream wall `#e9dbc2`, peach ashlar `#c29974`, porcelain white frames `#f5f3e9`, blue-grey glass `#667786`. Grey plinth `#a19e98`, sandy trim `#bc9f7f`, silver zinc `#9ca7ad`, muted red on the northern pavilion `#b77965`. Stone and zinc use `M_STONE`. Ordinary panes use the dark public profile. Warm gate-side glazing uses `M_PAVILION`.

## Ground

Retain the open western yard and the gap to Indigo. Collide the main and pavilion walls, gate piers and terrace supports. The arches stay open at pavement level. No premise or tenant signage.

## Night and hours

Night check: no night photo (cloud proxy blocks Commons/Flickr), family default + curator night score docs/design/aleje-smolna-reel-plan.md

Family: floodlit stone

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | cream main block and lower pavilions | soft cream | all night | kit_flood(FLOOD_SOFT) |
| lobby | inset glazing in the southern gate reveal and behind the west terrace | ivory | all night | kit_crown_band, kit_lobby (M_PAVILION) |

By day and in rain: the west and south stone warm at dusk. Cool daytime panes pick up the sky. Wet paving catches the warm entry below the softer cream front.

## Detail level and budget

L2 supporting site. Budget 2930 triangles in one merged building surface. `python3 -I tools/facade_budget.py casement_dressed:79 tenement_window:21 panes:34 shade:42 chimney:10 --base=1040 --budget=2930` estimates 2680 triangles before build. The reserve covers the portals, roof and support masonry. Render the four facade hours, isolated turntable and reel day/night at (−200, 230).

## Parts

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| main | two-tone L prism and shallow hip | 29.2 by 35.6 m | Smolna corner | cream and peach M_STONE, zinc M_STONE | silver L |
| street | kit_rhythm, kit_casements, kit_tenement_window HOOD, kit_lesenes, kit_shade | 8 and 11 axes, 3 levels | Smolna and courtyard | porcelain frame, stone hood, public_dark glass | bay rhythm and corner order |
| base | kit_ledge_ring and kit_shade | low plinth and horizontal courses | both street fronts | grey stone, peach ashlar | grounded base |
| pavilions | separate hipped prisms, kit_casements, kit_ledge_ring | 17.7 by 9.4 m south and 17.6 by 21.5 m north | mouths of the open yard | cream, peach and muted red M_STONE | lower silhouettes |
| gates | kit_open_portal and kit_ledge | 5.7 m wide centre, 3.3 m clear | south and north links | peach stone and sandy trim | open passage |
| terrace | three kit_open_portal arches and kit_balcony_run STONE_BALUSTERS | 9.5 by 3.25 m | centre of west front | sandy M_STONE | three-arch entrance |
| glass | kit_crown_band and kit_lobby | slim reveal panes and one 1.5 m door pane | south gate and terrace | warm M_PAVILION | brightest night detail |
