# Teatr Narodowy, Plac Teatralny 3

## 1. Identity

The Teatr Narodowy (National Theatre) building on Plac Teatralny 3, a light stone and plaster block
west of the Opera, with a limestone ground storey of wide piers and tall glazed openings and a
rounded corner with balconies toward Wierzbowa. Until now it was LoD2's plain grey mass with
tiny dark window slots painted by the shader (centrum.json landmarks "Teatr Narodowy", kind
theatre, h 14.2 m by the OSM tag, 21.3 m in LoD2). F asked for its windows to be fixed
(2026-12-20). Site key `teatr_narodowy`, built in `game/scripts/landmarks/old_town.gd`.

## 2. Massing

3D check: refs/narodowy/3dtiles/narodowy_top.png 2026-12-20

The mass stays LoD2's (a ring of faces round a roof full of plant boxes); the site changes its skin
and dresses faces only. The 3D views h000 to h270 show the same ring.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| main block | OSM outline "Teatr Narodowy", 52 corners, 2774 m2, 14.2 m tag | five storeys with a low recessed top row, flat roof with plant boxes, height 21.3 m in LoD2 | match: LoD2's mass kept, skin and faces ours |
| rounded corner (west) | short faces in the outline, 1.5 to 5 m each | a curved corner with a balcony at the string course | differs: dressed face by face (flat), the balcony and curve are not modelled |
| roof plant | inside the outline | stepped plant boxes and a low rooftop block | match: LoD2's roof kept |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| Plac Teatralny (south-east) | the long face toward the Opera and the square | 270 | refs/narodowy/streetview/LwrW5ZVYTSh3AuBfYy77QQ_h208.jpg | yes | limestone ground storey, wide piers and tall arched-headed dark glazed openings; a string course; plaster upper storeys with dark-framed windows in rows; a top row of low windows under a cornice; balconies at the corner |
| Wierzbowa (north-west) | the long street face | 90 | refs/narodowy/streetview/jU-gjIIqpJ4u25V7VQEAdQ_h129.jpg | yes | the same order: a limestone base with wide piers and openings (garage doors at the ends), four rows of dark four-pane windows, the top row small in pairs, a plain cornice |
| yard side | the faces behind, toward the courtyard and neighbours | 0 | none (no street sees it; dressed with the same grid from the 3D view) | no | the 3D view shows plain plaster with a window grid |

## 4. Roof

LoD2's flat roof and plant boxes, unchanged, in the shared grey (`#6e6d68`). A cornice runs round every face.

## 5. Colour and material

| Part | Colour | Material code |
| --- | --- | --- |
| Plaster walls | #ebe8df | M_STONE |
| Limestone ground storey, piers | #cfc3a4 | kit_ledge |
| String course, cornice | #dcd7c8 | kit_ledge, kit_cornice |
| Window frames | #2c3036 | kit_casement |
| Glass | #262b32 | pane, lit by `public_dark` |

## 6. Ground

No collision of its own: the mass is LoD2's. The ground storey's openings are windows, not doors.

## 7. Night and hours

Night check: no night photo (the building is a theatre: dark, family default), family default

Family: residential grid

Profile: public_dark

A theatre block with a stage house: its windows are mostly dark at night, a few lit on the ground storey from `public_dark`.

| element | where | colour | hours | kit |
| --- | --- | --- | --- | --- |
| none | no crown, flood or letters on the block; the panes follow the profile | n/a | n/a | kit_night("public_dark") |

By day and in rain: the pale plaster takes the low sun and stays soft in shade; the limestone base reads a step darker; the dark panes mirror the sky.

## 8. Detail level and budget

L2, budget 4000 triangles. This is an exception to the L2 cap of 3000: the block is 160 m of faces round a ring. Measured 2026-12-20: 3744 triangles for the whole site.

```sh
python3 -I tools/facade_budget.py casement_dressed:60 casement:200 ribbon:20 --base=300 --budget=4000
```

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| base | `kit_ledge` | 6.1 m tall, 0.05 m proud | every face | M_STONE limestone | the ground storey |
| slab | `kit_ledge` | 14.9 m tall, 0.1 m proud | every face, 0.35 m short of each corner | M_STONE plaster | what the windows stand on |
| string | `kit_ledge` | 0.35 m tall, 0.12 m proud | at 6.1 m | M_STONE light | the string course |
| cornice | `kit_cornice` (faces of 6 m and more) | 0.4 m, 0.5 m proud | at 21.3 m | M_STONE light | the eave |
| openings | `kit_casement` MULLION with stone trim | 3.8 x 4.7 m | one a 5.8 m bay | frame dark, pane lit | tall ground-storey openings |
| windows | `kit_casement` CROSS | 1.9 x 2.1 m | four rows a 3.5 m bay | frame dark, pane lit | the upper rows |
| ribbon | `kit_ribbon` | 1.1 m tall | at 19.4 m | frame dark, pane lit | the top row of low windows |
