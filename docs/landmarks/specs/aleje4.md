# Aleje Jerozolimskie 4 · Smolna 11

## Identity

Warm white frontage, tall end balcony stacks, narrow dark rails and a broad blue-grey roof.
Two rear wings and their small stair turret face Smolna. On the avenue, a black pub awning
and two white café umbrellas sit left of the lit glass lobby marked SMOLNA 11.

## Massing

3D check: refs/aleje_mid/3dtiles/aleje_mid_top.png 2026-12-14, with aleje_mid_h180 and aleje_west_h000.

| Volume | Map | 3D view | Verdict |
| --- | --- | --- | --- |
| (−2,120) | 24.1 m LoD2, 293 m², 16 corners | Four storeys on each side of a taller stair notch, including the glazed shop level | match: existing 12.65 m wing eaves and tall stair |
| (4,129) | 24.1 m LoD2, 188 m², four corners | Straight avenue range with a blue-grey pitched roof and three dormer runs | match: existing main range above the six upper rows |
| Adjoining walls | Sites aleje2 and aleje4a | Short party steps at the roof | not ours: contiguous neighbouring sites |

## Facade

| Side | Faces | View | Photo | Hero | Shows |
| --- | --- | --- | --- | --- | --- |
| South | Aleje Jerozolimskie | 0 | refs/smolna11/photos/smolna11-front-day.png refs/aleje2/streetview/jrTjrJHbGKGI3Bx1aCuALg_h328.jpg | yes | Seven axes, deep end loggias with dark open rails, individual low rails and a top cross run. Two white umbrellas and a black slatted pub hood left of the glazed address lobby |
| North | Smolna | 180 | refs/aleje2/street/map_1338100884903751.jpg refs/aleje2/streetview/KGrHmiEAxwcWMgGIBm1uTw_h108.jpg | no | Two four-storey wings with shop glass, flanking a tall gated stair and its narrow glass column |

South rhythm `[1.3, 1, 1.05, 1, 1.05, 1, 1.3]`. Ends carry 1.42 m deep loggias with dark pickets,
low middle doors have fine open rails, and a long rail crosses the top centre. Attached side walls
have only exposed roof steps.

## Roof

Aleje mid top and h180 give a blue-grey shallow pitched roof and low dormer strips.
Two lower brown roof aprons on Smolna frame the stair head's small hip.

## Colour and material

Warm white plaster #dddcd1, charcoal rails #42474b, ivory frames #e6e4db.
Roof #647786, glazing steely blue. Walls and roof use M_STONE.

## Ground

The avenue entrance in F's photo belongs to this house, on the next parcel west of the culture
centre. The coordinate estimate in the brief falls farther west. Dark slats and a gold sign top
the pub's basement stair in the third bay from the west. A brick cheek planter and leafy shrub mark
its east side, with two striped sling chairs and a board by the stair. The next bay holds the
independent glass address lobby. On Smolna, shop glass fills the ground floors of the lower
wings and dark iron bars close the central stair approach.

## Night and hours

Night check: refs/smolna11/photos/smolna11-irish-pub-night.png 2026-12-14
Family: residential grid, neon and letters
Profile: flats_warm

| Element | Where | Colour | Hours | Kit call |
| --- | --- | --- | --- | --- |
| Letters | Pub fascia below the slats | Gold #ffcf8c | Dusk to dawn | kit_letters M_LAMP |
| Edges | Small lamp under the pub fascia | Warm white #ffe2bc | Dusk to dawn | kit_edge_line |
| Lobby | Glazed SMOLNA 11 door and transom | Cream | Dusk to dawn | kit_curtain_grid M_PAVILION |
| Stairwells | Central rear head | Cool #D7E8FF target | Dusk to dawn | kit_stair_strip |

By day and in rain: the avenue plaster takes low sun and the lobby glass picks up the sky. The
gold fascia and cream transom make two adjacent warm highlights above the paving.

## Detail level and budget

L2, 2150 triangles. The established house measured 1709 before the refit. Pre-build facade_budget
estimate for the refit was 2120, including the original house mesh, the street props and 176
merged letter triangles. Turntable, driving closeups and the (0,182) reel still.

## Parts table

| ID | Shape | Size | Position | Material | Feature |
| --- | --- | --- | --- | --- | --- |
| Avenue range | indented prisms, kit_casements and kit_balcony_run | 28 m, seven axes | South | M_STONE, M_PANE | Deep loggias and open dark rails |
| Rear wings | prisms, kit_panes, kit_curtain_grid and kit_stair_strip | Two four-storey wings and one tall stair | North | M_STONE, M_PANE, M_PAVILION | Glazed shops and gated stair on Smolna |
| Roof | pitched solids and low dormer ribbons | 28 m plus returns | Crown | M_STONE, M_PANE | Blue-grey silhouette |
| Address lobby | kit_curtain_grid and kit_letters | 2.4 m, set back 1.23 m | Fourth south bay | M_STONE, M_PAVILION | Lit SMOLNA 11 door and address transom |
| Pub stair and awning | Stair treads, slatted hood, kit_letters and kit_edge_line | 3.1 m across the hood | Third south bay | M_STONE, M_LAMP | Sheltered basement door and gold SZMARAGD PUB fascia |
| Terrace | Pitched umbrellas, sling chairs, planter, shrub and board | Two umbrellas and two chairs | West of stair and beside brick cheek | M_STONE | White canvas and a brick-framed stair |
