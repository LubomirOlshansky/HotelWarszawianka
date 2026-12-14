# Aleje Jerozolimskie 6

## Identity

The postwar end block beside SOWA. The avenue facade sits above a black storefront with a blue
door marked 6, silver ductwork and a red portrait panel. The short west end has shallow stone
joints, a dark central stack and an unlit white JETLAG roof panel.

## Massing

3D check: refs/aleje_mid/3dtiles/aleje_mid_top.png 2026-12-14, checked with the surrounding area orbits and the model top.

| Volume | Map | 3D view | Verdict |
| --- | --- | --- | --- |
| Main commercial part | `centrum.json` 157, 49 × 23 m, h 27.4 m | One mapped perimeter around three heights | fixed: reuse one exterior exclusion perimeter with the pavilion, split at the surveyed end wall |
| End block | LoD2 26 m and 28 m bands near (−37,140) | Six upper window tiers, pitched south shoulder, flat plant deck, shallow roof sign | fixed: about 13 × 15 m for the tower proper, with a 4 m podium return front and rear |
| Link and hall | LoD2 7 and 10 m bands near (−47,143) and (−65,152) | Low green roofs west of the tall slice | not ours: pavilion and link assigned to the SOWA site |
| Western annex | 4.3 m OSM part at (−78,161) | Cream entrance volume beside the lawn | not ours: the western entrance belongs to the pavilion |
| Eastern parts | h 24.1 m near (−18,136), (−24,127), (−2,120) | Adjoining block with its own roof and repeated balconies | not ours: generic city pending the Aleje 2 run |

## Facade

| Side | Faces | View | Photo | Hero | Shows |
| --- | --- | --- | --- | --- | --- |
| west | pavilion and lawn | 270 | refs/sv_aleje_n/streetview/PPcHTFZQ2P2sOR-ji5Zonw_h020.jpg | yes | Three axes and six tiers of pale-framed windows, narrower dark centre, broad white sign over cornice |
| south | Aleje | 0 | refs/jerozolimskie6/photos/luzztro-day-front.png refs/sv_aleje_n/streetview/gNUvTvPdzPBmSd4kAHGasQ_h020.jpg | yes | Paired pale window runs and balcony stack above the black fascia, blue door 6, silver ducts and red Hello portrait |
| north | Smolna | 180 | refs/sowa/streetview/KGrHmiEAxwcWMgGIBm1uTw_h210.jpg refs/sowa/streetview/c7hALBvFBNLaLBFXLHmfUQ_h166.jpg | no | Pale jointed wall with a narrow window stack beside deep balconies, dark lobby entrance in low wing |
| east | attached neighbour | 90 | none (party wall seam is enclosed by the next block) | no | The adjacent slab meets the plain party wall, leaving a short roof step visible from above |

West `kit_rhythm` weights `[1.15,0.85,1.15]`. South `[1,1.25,1.1]` places a balcony recess in
the last axis. The north wall has `[-0.65,1.35,1.15]` with the balcony in the wider bay.

## Roof

The Aleje mid top and h000 show a charcoal shoulder with two openings facing south below the flat
plant deck. The deck has pale edging, low housings and vents. The white JETLAG sign sits on the pavilion end
above a slim cornice. It faces the pavilion and remains unlit.

## Colour and material

Grey avenue stone and pale end walls, dark grey balcony and fascia accents, and grey-white frames with
cool glass. Recesses use charcoal. The sign is white with grey-blue lettering.

## Ground

Dark glazing flanks the blue doorway. The eastern bay carries the portrait beside two high
condenser units. The Smolna side has a glazed entry and a low service apron. Colliders follow the
exposed outer walls along the avenue and Smolna and around the two junctions.

## Night and hours

Night check: refs/jerozolimskie6/photos/luzztro-night-red.jpg refs/jerozolimskie6/photos/luzztro-hello-panel-night.jpg 2026-12-14 (reference review).
Family: floodlit stone, neon and letters
Profile: public_dark

| Element | Where | Colour | Hours | Kit call |
| --- | --- | --- | --- | --- |
| flood | whole avenue elevation and black ground floor | deep red, strongest low | dusk to dawn | kit_flood(FLOOD_RED) |
| edges | two upper uprights and short ground-floor entrance strips | white | dusk to dawn | kit_edge_line |
| screen | LUSTERKO wordmark on the pavement in front of the blue door | white with green outline | dusk to dawn | kit_paving_trace |
| lobby | Smolna-side glazed entrance | cool white | dusk to dawn | kit_lobby |
| letters | west roof panel | grey-blue | unlit | kit_letters with M_STONE |

By day and in rain: low sun brings out the stone joints and blue door. Red facade light meets the
white-green projection on the avenue-side path. The west roof panel stays dark.

## Detail level and budget

L2. Triangle budget 1700, from a 1530 triangle prebuild estimate including the planes, stone
joints, windows, balcony stacks, sign and roof. Check the shared reel frame from (−60,172).

## Parts table

| Id | Shape | Size | Position | Material | Feature |
| --- | --- | --- | --- | --- | --- |
| end_block | prism | 13 × 15 × 27 m | east of SOWA link | pale stone | tall white mass |
| podium | stepped prisms and shop band | 4 m returns | avenue and Smolna base | stone and glass | dark skirt and lobby |
| club | kit_curtain_grid, kit_bent_duct, portrait panel and kit_paving_trace | one doorway and projection | Aleje apron | black fascia, blue door, red panel and lit strokes | LUSTERKO |
| windows | kit_casements and kit_joints | six tiers | west, south and north | pale frames and cool pane rows | panel rhythm |
| balconies | kit_loggia and kit_balcony_run | stacked | near east seam | grey rails | dark recessed columns |
| cap | raised parapet and shallow boxes | 13 × 15 m | above the sixth tier | charcoal with pale edging | roof outline |
| panel | shallow box and kit_letters | about 14 × 1.5 m | above west cornice | M_STONE | unlit JETLAG sign |
