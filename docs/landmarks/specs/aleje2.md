# Aleje Jerozolimskie 2 · Dom Chmur

## Identity

Sandy postwar panel grid above a black two-height glass base, alternating projecting
balconies and deeper stacks, thin multicolour fascia around the east corner, and a charcoal
attic behind the stone cornice.

## Massing

3D check: refs/aleje_mid/3dtiles/aleje_mid_top.png 2026-12-13

| Volume | Map | 3D view | Verdict |
| --- | --- | --- | --- |
| Main shaft at (36,108) | 27.4 m LoD2, 730 m², 15 corners | Five flat rows above the podium, stepped Smolna wall and east wing | fixed: separate the recessed crown from the 24 m cornice |
| Podium at (56,106) | 7.6 m LoD2, 387 m², 7 corners | Long glass projection and east wrap, flat terrace | fixed: join the podium to the shaft at the rear with a stone ground storey |
| Attic and stair head | Included in 27.4 m | Two long low glazed strips, short dormers in the gap and a deeper east stair volume | fixed: glaze the two setback volumes and restore three small intermediate dormers |
| Four parts west of the shaft | 24.1 m LoD2 each | Two houses with separate roof silhouettes | not ours: aleje4 and aleje4a |
| Chopin at (10,83) and across Smolna | Independent buildings | Visible beyond the Smolna street gap | not ours: existing city buildings |

## Facade

| Side | Faces | View | Photo | Hero | Shows |
| --- | --- | --- | --- | --- | --- |
| South | Aleje Jerozolimskie | 0 | refs/aleje2/streetview/GpV9bo9x4kmQmSR2y4KVdA_h337.jpg refs/sv_aleje_n/streetview/jrTjrJHbGKGI3Bx1aCuALg_h020.jpg refs/sv_aleje_n/streetview/GpV9bo9x4kmQmSR2y4KVdA_h339.jpg | yes | Five rows, thirteen active axes and a blind end margin, dark two-height glass with broad posts and inset double doors |
| East | Powiśle car park | 90 | refs/aleje2/streetview/ogA3VgqAWkmZX5TgCG0Hig_h242.jpg refs/sv_smolna/streetview/ogA3VgqAWkmZX5TgCG0Hig_h270.jpg | yes | Four axes, dark glazed corner return, fascia letters above the coloured edge and an open terrace rail |
| North | Smolna | 180 | refs/aleje2/streetview/AsIRu-yT7OQM2r_Qs4WIHQ_h174.jpg refs/sv_smolna/streetview/AsIRu-yT7OQM2r_Qs4WIHQ_h090.jpg | no | Three groups of casements, broad stone projections and raised door landings over basement grilles |

South rhythm `[1.12, 1, 1.08, 1, 1.12, 1, 1.1, 1, 1.08, 1, 1.08, 1, 1.08, -0.72]`.
Use three-light casements, balcony axes 2, 4, 8 and 10 and 1.36 m deep loggias with open rails
on axes 6 and 12 (counted from 1). Keep the lowest row clear of projecting slabs. Fit the east
rhythm `[-0.62, 1.02, 1.1, 1.05, 1, -0.38]` inside stone end piers.
The west party wall joins the white house. The low west glass return faces its recessed entrance.

## Roof

Aleje mid top and h000 show a charcoal terrace edged with pale stone, two glazed attic strips
with short dormers between them, a taller corner stair head and staggered flues. The open
terrace rail in ogA…h270 follows the south and east edges of the podium.

## Colour and material

Sandstone #b5aa94, graphite fascia and rails #252a2c, warm ivory frames #e6e4db.
Deep blue-black glazing #131b23 with M_PAVILION at the base. Charcoal roof planes and pale concrete edges
use M_STONE.

## Ground

Low plinth along the avenue with framed double doors in the glass. Keep the planted walk and
car park open. On Smolna, short side flights reach raised landings above the basement grilles.

## Night and hours

Night check: refs/aleje2/night/aleje2_night_1.jpg 2020-06-22. Scattered warm flats and a lit podium band (then another tenant, cool white). night_2 is the current house sign: a warm yellow neon script in the window under a painted colour band. That band was not caught after dark, so its glow stays a display choice.
Family: residential grid, neon and letters
Profile: flats_warm

| Element | Where | Colour | Hours | Kit call |
| --- | --- | --- | --- | --- |
| Edges | South and east under the cream fascia | Red, amber, green and blue | Dusk to dawn | kit_edge_line |
| Letters | South and east fascia above the coloured strip | Warm ivory #fff0d2 | Dusk to dawn | kit_letters M_LAMP |
| Lobby | Alternating closed and open foyer bays along podium | Cream | Dusk to dawn | kit_curtain_grid M_PAVILION |
| Stairwells | Smolna stair bay | Cool #D7E8FF target | Dusk to dawn | kit_stair_strip |

By day and in rain: the south stone warms in low sun and the glass catches the sky. Broken foyer panes and the fascia sit above the wet avenue.
Ordinary panes follow the grouped flats profile and the curator's #FFD494 warm target using the shared window tones.

## Detail level and budget

L3, 3350 triangles. Pre-build facade_budget estimate 3032 triangles, including roof, core,
fascia and ground allowance. Turntable, driving closeups with wet row and (40,150) reel still.

## Parts table

| ID | Shape | Size | Position | Material | Feature |
| --- | --- | --- | --- | --- | --- |
| Slab | prism and stepped crown | 56 × 18 × 27 m | Above the corner podium | M_STONE | Postwar silhouette |
| South | kit_joints, kit_casements and kit_balcony_run in indented shaft | 13 axes, five rows | Aleje | M_STONE, M_PANE | Panel cadence and open loggia rails |
| Culture podium | kit_curtain_grid, kit_ledge, kit_edge_line and kit_letters | 64 × 7 m plus short returns | Avenue and car park | M_PAVILION, M_STONE, M_LAMP | Double doors, Dom Chmur and terrace rail |
| Smolna | kit_panes, kit_stair_strip and kit_door over stepped stone volumes | Three groups and rear return | North of slab | M_PANE, M_STONE | Broad piers, raised landings and grilles |
| Attic | setback prisms, kit_ribbon and kit_chimney | 2–3 m tall, flues above | Above cornice | M_STONE, M_PANE | Two glazed strips and intermediate dormers |
