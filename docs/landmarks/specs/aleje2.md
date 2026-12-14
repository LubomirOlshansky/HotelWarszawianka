# Aleje Jerozolimskie 2 · Dom Kultury Śródmieście

## Identity

Sandy postwar panel grid above black double-height glass, alternating projecting balconies
and deeper stacks, a charcoal attic and a thin rainbow strip turning the east corner.
Framed art and SPOKO lettering fill the low display tier under the institution's name.

## Massing

3D check: refs/aleje_mid/3dtiles/aleje_mid_top.png 2026-12-14

| Volume | Map | 3D view | Verdict |
| --- | --- | --- | --- |
| Main shaft at (36,108) | 27.4 m LoD2, 730 m², 15 corners | Five flat rows above the podium, stepped Smolna wall and east wing | match: model separates the recessed crown from the 24 m cornice |
| Podium at (56,106) | 7.6 m LoD2, 387 m², 7 corners | Long glass projection and east wrap, flat terrace | match: 64 m front wraps the east corner and meets the shaft's rear stone ground storey |
| Attic and stair head | Included in 27.4 m | Two long low glazed strips, short dormers in the gap and a deeper east stair volume | match: two low strips, three intermediate dormers and a taller east head |
| Four parts west of the shaft | 24.1 m LoD2 each | Two houses with separate roof silhouettes | not ours: aleje4 and aleje4a |
| Chopin at (10,83) and across Smolna | Independent buildings | Visible beyond the Smolna street gap | not ours: existing city buildings |

## Facade

| Side | Faces | View | Photo | Hero | Shows |
| --- | --- | --- | --- | --- | --- |
| South | Aleje Jerozolimskie | 0 | refs/aleje2/photos/dom-kultury-srodmiescie-ground-floor.png refs/aleje2/streetview/GpV9bo9x4kmQmSR2y4KVdA_h337.jpg refs/sv_aleje_n/streetview/jrTjrJHbGKGI3Bx1aCuALg_h020.jpg | yes | Five rows, thirteen active axes and a blind end margin, black double-height glass with broad posts, framed posters, white SPOKO and dark DOM KULTURY ŚRÓDMIEŚCIE over the rainbow edging |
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

Sandstone #b5aa94, black metal shop frames and rails #22272c, warm ivory residential frames
#e6e4db. Black glass #0c1014 takes a muted reflection in the upper tier with M_STEEL. One
leaf per entrance and a small foyer pane use M_PAVILION. Charcoal roof planes, pale concrete
fascia and dark fascia letters use M_STONE.

## Ground

Low plinth along the avenue with framed double doors, eight small original art posters in the
low display tier and SPOKO in a dark bay. The full institution name sits on the south fascia,
with a compact DKŚ on the east return to fit the merged mesh budget. The planted walk and car
park stay open. On Smolna, short side flights reach raised landings above the basement grilles.

## Night and hours

Night check: refs/aleje2/night/aleje2_night_1.jpg 2020-06-22 is the previous pass's archival check for scattered warm flats and a lit podium, before the current frontage. This pass has the daylight photo and F's requested glow along the glazing and the coloured edge.
Family: residential grid, neon and letters
Profile: flats_warm

| Element | Where | Colour | Hours | Kit call |
| --- | --- | --- | --- | --- |
| Edges | South and east under the cream fascia | Blue, teal, raspberry, orange and straw | Dusk to dawn | kit_edge_line |
| Letters | SPOKO in the dark south display bay | Warm ivory #fff0d2 | Dusk to dawn | kit_letters M_LAMP |
| Lobby | One leaf per entrance and the small foyer pane in the south glass | Cream | Dusk to dawn | kit_curtain_grid M_PAVILION |
| Stairwells | Smolna stair bay | Cool #D7E8FF target | Dusk to dawn | kit_stair_strip |

By day and in rain: the south stone warms in low sun and the glass catches the sky. Broken foyer panes and the fascia sit above the wet avenue.
Ordinary panes follow the grouped flats profile and the curator's #FFD494 warm target using the shared window tones.

## Detail level and budget

L3, 3350 triangles. The ground-floor refit's pre-build facade_budget estimate is 3349
triangles including the retained shaft, attic, terrace rails and Smolna face.
Turntable, driving closeups with wet row and (40,168) reel still.

## Parts table

| ID | Shape | Size | Position | Material | Feature |
| --- | --- | --- | --- | --- | --- |
| Slab | prism and stepped crown | 56 × 18 × 27 m | Above the corner podium | M_STONE | Postwar silhouette |
| South | kit_joints, kit_casements and kit_balcony_run in indented shaft | 13 axes, five rows | Aleje | M_STONE, M_PANE | Panel cadence and open loggia rails |
| Culture podium | kit_curtain_grid, fascia faces, kit_edge_line, kit_letters and framed graphic panels | 64 × 7 m plus short returns | Avenue and car park | M_PAVILION, M_STEEL, M_STONE, M_LAMP | Double doors, art posters, Dom Kultury Śródmieście and terrace rail |
| Smolna | kit_panes, kit_stair_strip and kit_door over stepped stone volumes | Three groups and rear return | North of slab | M_PANE, M_STONE | Broad piers, raised landings and grilles |
| Attic | setback prisms, kit_ribbon and kit_chimney | 2–3 m tall, flues above | Above cornice | M_STONE, M_PANE | Two glazed strips and intermediate dormers |
