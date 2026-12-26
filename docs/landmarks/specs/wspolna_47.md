# Wspólna 47/49

Wspólna 47/49 at (-797, 835) stands south of Wspólna behind the Marszałkowska frontage and faces north toward Wspólna. The approach from the west is in `refs/a_wsp47/street/map_1570965790498559.jpg`. The labelled frames e and f identify the set-back office as building 416.

## Identity

- Pale horizontal bands and dark ribbon windows step back over grey lower walls.
- A low curved courtyard deck and a taller, round-ended west stair on its own wing.
- Green felt above each step and on the long upper service roof, with scattered plant and pale edges.

## Massing

3D check: refs/aleje_marsz/3dtiles/aleje_marsz_top.png 2026-12-26 for the north terrace, with h045, h090, h315 and labelled frames e and f for the rest of the office.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| base and curved court | 416, one ring tagged 27.4 m; LoD2 roof band near 7 m | low roof follows the scooped west courtyard | fixed, retain the curve in the low base and step the floors back from it |
| middle range and west wing | LoD2 bands around 24–25 m | pale banded wing branches toward the round stair, with a low terrace under the projecting head | fixed, separate the middle terrace from the main bar |
| main bar | LoD2 band about 31 m above the footprint's lowest sample | long green deck above two set-back office floors | fixed, break the outline at the visible roof terraces |
| stair and plant | upper LoD2 levels near 34 m are grouped inside 416 | circular west-end stair cap and raised service enclosure on the main green roof | fixed, build them as separate volumes |
| neighboring wings | parts 1573, 8689 and 1570 | independent masonry buildings around the same block | not ours, retain their mapped centers and LoD2 runs |

## Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| north | Wspólna approach | 180 | refs/a_wsp47/street/map_1570965790498559.jpg, refs/a_wsp47/street/map_1315759986469697.jpg | yes | pale and dark lower joinery in the street approach, with the recessed upper volume read in frame f |
| west | access court | 270 | none (the west wing and stair are behind the street frontage and are read in h090 and frame f) | no | grey base, dark ribbons and round stair at the wing end |
| south | adjoining court | 0 | none (frame e and h315 show the back terraces beyond the neighboring buildings) | no | stepped roof, pale bands and shorter dark glazing runs |
| east | yard behind Marszałkowska | 90 | none (the intervening slab blocks street views, with the face visible in frame e) | no | darker wall at the foot and shorter squared openings below the pale upper bands |

Match the horizontal ribbon rhythm across each office row with the gaps at the courtyard and the stair. The ribbon glass is consistently dark grey-blue. The west stair rises beyond the final ribbon as a separate pale cylinder.

## Roof

Muted grey-green felt on all three roof levels. Pale rims read against the green decks, with a long raised service box and pale equipment around the upper roof.

## Colour and material

| part | colour | material |
| --- | --- | --- |
| wall and plinth | pale grey #c7c8c3 over grey #969999 | M_STONE |
| slab edges | off-white #e4e4dd | M_STONE |
| window ribbons | dark slate #353f48 | M_PANE |
| roof felt | muted green-grey #53716b | M_STONE |

## Ground

The perimeter has its own wall collision. Higher walls and the stair drum carry collision at their elevation. The plan is stored with the model for use in both city paths.

## Night and hours

Night check: refs/a_m87/street/map_1141683101915926.jpg 2026-11-28, used for the surrounding block's brightness. The recessed office is out of view, so its upper ribbons use the office family pattern.

Family: office tower

Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | north entry | neutral white | dusk and evening | kit_lobby |
| stairwells | round stair portholes on west wing | soft cool white | evening and late | facade kit disc with Use.LOBBY panes |

By day and in rain: the roof edges remain light above the green terraces. The dark ribbon glazing reflects the sky and the entry reflects on the wet approach.

## Detail level and budget

L3, triangle budget 4500 in `check_mesh_quality.gd`. The shell, glazing and roof plant share the city's building surface.

## Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| base | angular perimeter with curved yard | 6.5 m high | full plot | M_STONE, M_PANE | curved wall and low green deck |
| middle | stepped branching mass | terrace at about 23 m | around the court | M_STONE, M_PANE | pale bands between dark ribbons |
| head | set-back main bar | about 29 m high | above middle range | M_STONE, M_PANE | upper ribbons and green deck |
| stair | faceted cylindrical end | about 5 m across | west wing | M_STONE, M_PANE | round cap and stacked stair panes |
| plant | long service house and machinery | about 3 m above main deck | upper roof | M_STONE | sheet housings on green felt |
