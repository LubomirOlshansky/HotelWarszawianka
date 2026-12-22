# PEPEO, Grzybowska 53/57, game (−2416, 2), south side of Grzybowska facing north

## Identity

The map names the tower Pekao Tower. Its beige stepped crown, office-green pane grid, long plinth
and solid party walls identify the retained block. The game sign reads PEPEO ŻUBR. The supplied
Street View shows the approach through trees with limited visibility of the entrance and no legible
number. [Building record](https://www.urbanity.pl/mazowieckie/warszawa/pekao-tower%2Cb295)

## Massing

3D check: refs/platinum_prosta/t_platinum_prosta_top.png 2026-12-20, with h090, h180 and h315.

| Volume | Map | 3D view | Verdict |
| --- | --- | --- | --- |
| Office shaft | OSM steps at 66, 73 and 80 m plus a tagged 85 m top. LoD2 roof bands reach about 82 m. | Beige square shoulders step up around the green glass centre. | Match. Keep the imported stepped roof at 82.2 m. |
| Base and party walls | Approximately 61 × 33 m outline, LoD2 base rooftops at 14–22 m | Long podium on the tower's west side, with opaque end walls and a gridded public front | Match. The base, canopy and enclosed joins stay in the retained block. |
| Neighbours | Separate parcels along Grzybowska and the south court | Low independent street walls beyond the block boundary | Not ours. Retain the supplied street context. |

## Facade

Keep the imported beige stonework and green glass, including the two-sided shaft returns, the
lower canopy and the opaque party walls. The imported geometry fixes the bays, sill positions and
reveal widths. The tower sign remains on the separate, tappable `pepeo_tower` site.

| Side | Faces | View | Photo | Hero | Shows |
| --- | --- | --- | --- | --- | --- |
| Northeast approach | Walk towards Grzybowska | 135 | refs/pepeo/streetview/GDOwPCNoUF7DF9iyz6RSNA_h319.jpg | yes | Approach beside the tree belt. Trees obscure the public entrance. |
| East | Neighbouring court | 90 | refs/pepeo/streetview/GDOwPCNoUF7DF9iyz6RSNA_h279.jpg | no | Through foliage, the lower wall and courtyard edge. The orbit shows the stepped upper return. |
| South oblique | Courtyard | 45 | refs/pepeo/streetview/GDOwPCNoUF7DF9iyz6RSNA_h239.jpg | no | Shadowed lower glazing and the tree-lined court. |
| West | Abutting low frontage | 270 | none (no exterior frame of the party wall in the pack) | no | The top view shows the stepped join to the lower west volume. |

## Roof

Keep the imported shoulders and the 82.2 m crown. The OSM name resolves the card and sign site.
The retained LoD2 top band gives the roof-height reference for the imported body.

## Colour

Imported green panes #2f7067, #709b98 and #94b5b1 sit among beige masonry panels. Preserve those
swatches and the model's solid trims through the existing building material.

## Ground

The block owns the canopy, plinth, party walls and collision. The tower entry owns the picking
area and sign. The approach from Grzybowska is the comparison view for the canopy and lower grid.

## Night and hours

Night check: no night photo (the supplied exterior scenes are daylight and the lower front is screened by trees).
Family: office tower, neon and letters
Profile: office_rows for timing. Imported M_PANE triangles use the A1b office-room class with
their own authored bay positions and ranks, without a curtain ID.

| Element | Where | Colour | Hours | Kit call |
| --- | --- | --- | --- | --- |
| Letters | Crown sign record | Warm white | Day and night | `_crown_signs` through the existing sign atlas |

By day and in rain: green glass stays between pale masonry. Office lighting is sparser on Saturday
evening and the solid party wall stays dark.

## Detail level and budget

L2 triangle budget 18423, retained block exception. The source contains 18,423 triangles.
The normal block builder emits 17,088 triangles after filtering. Its existing mesh probe baseline
is 129 coplanar overlaps and four unsupported groups. The sign site emits one atlas record.

## Parts table

| ID | Shape | Size | Position | Material | Feature |
| --- | --- | --- | --- | --- | --- |
| Imported body | Stepped block with physical windows and end walls | 61 × 33 m base, 82.2 m top | Grzybowska 53/57 | Shared building surface, M_PANE and M_STONE | Green office grid and beige party walls |
| Crown name | Sign atlas record | One sign | Existing crown position | Shared sign atlas | PEPEO ŻUBR |
