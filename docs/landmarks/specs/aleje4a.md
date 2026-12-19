# Aleje Jerozolimskie · Grey house beside No. 6

## Identity

Short grey stone house with three adjacent columns of projecting balconies, a recessed top
gallery, a charcoal shop base and a dark pitched roof. A narrow stair strip rises between
two low shop projections and the rear balcony stacks.

## Massing

3D check: refs/aleje_mid/3dtiles/aleje_mid_top.png 2026-12-13

| Volume | Map | 3D view | Verdict |
| --- | --- | --- | --- |
| (−24,127) | 24.1 m LoD2, 172 m², ten corners | Two end pieces around a short recessed Smolna wall, with low shops flanking the stair | fixed: bring both street-level shops forward and retain the rear notch |
| (−18,136) | 24.1 m LoD2, 181 m², five corners | Straight avenue range with a recessed top gallery below the dormer strip | fixed: set the gallery behind the three central balcony bays |
| No. 6 west of the join | Separate Aleje 6 and SOWA sites | Distinct taller white end and low green pavilion | not ours: jerozolimskie6 and sowa |

## Facade

| Side | Faces | View | Photo | Hero | Shows |
| --- | --- | --- | --- | --- | --- |
| South | Aleje Jerozolimskie | 0 | refs/aleje2/streetview/jrTjrJHbGKGI3Bx1aCuALg_h299.jpg refs/aleje_mid/3dtiles/aleje_mid_h000.png | yes | Three adjacent balcony stacks between broad outer casements, recessed top gallery and charcoal shops below |
| North | Smolna | 180 | refs/aleje2/street/map_1615812780058071.jpg refs/aleje2/streetview/KGrHmiEAxwcWMgGIBm1uTw_h162.jpg | no | Two deeper balcony stacks and low projecting shops either side of the narrow stair entrance |

South rhythm `[1.25, 0.94, 0.95, 0.94, 1.25]`. Axes 2 to 4 carry compact projecting balconies
with dark metal and solid infill. The gallery above these axes is recessed 1.30 m.
Both party walls meet adjoining houses.

## Roof

Aleje mid top and h315 show a charcoal pitch with a short line of dormer heads and a stepped
rear cap with short runs of reddish sheet metal.

## Colour and material

Grey stone #9c9589, charcoal fascia #282c30, pale frames #e6e4db.
Roof charcoal, with muted red-brown rear seams on M_STONE.

## Ground

Dark shopfront and a glazed offset doorway on Aleje. Two single-storey Smolna shops
project 1.65 m on either side of the stepped central door.

## Night and hours

Night check: no night photo (cloud proxy blocks Commons/Flickr), family default + curator night score /tmp/zone/briefs/astra-plan.md
Family: residential grid
Profile: flats_warm

| Element | Where | Colour | Hours | Kit call |
| --- | --- | --- | --- | --- |
| Lobby | Shop doorway on Aleje | Cream | Dusk to dawn | kit_lobby |
| Stairwells | Between the Smolna balcony stacks | Cool #D7E8FF target | Dusk to dawn | kit_stair_strip |

By day and in rain: the balcony slabs shade the stone. The narrow entrance breaks the dark wet frontage.

## Detail level and budget

L2, 1600 triangles. Pre-build facade_budget estimate 1400 triangles including roof and plinth.
Turntable, driving closeups and the (−10,165) reel still.

## Parts table

| ID | Shape | Size | Position | Material | Feature |
| --- | --- | --- | --- | --- | --- |
| Front | kit_casements and kit_balcony_run | Five axes | Aleje | M_STONE, M_PANE | Three adjacent balcony stacks and a recessed top gallery |
| Back | kit_panes, kit_balcony_run and kit_stair_strip | Two stacks | Smolna | M_STONE, M_PANE, M_PAVILION | Recess and narrow staircase |
| Base | projecting prisms, kit_curtain_grid, kit_door and kit_lobby | 20 m on Aleje, two shop volumes on Smolna | Street level | M_STONE, M_PAVILION | Dark shops and stepped stair entrance |
| Roof | pitched roof, low dormers, flues | 20 m | Crown | M_STONE | Small charcoal roof with rear joins |
