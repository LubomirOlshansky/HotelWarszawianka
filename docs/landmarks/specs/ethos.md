# Ethos, Plac Trzech Krzyży

## 1. Identity

The former Holland Park office building at Plac Trzech Krzyży 10/14
has a rounded stone nose on Książęca, tall dark shop glazing facing the
square, a long slanted zinc roof light, and a glazed court beside a
planted garden wing. The 2017 refurbishment made the square frontage
eight metres high at the retail base. [Chapman Taylor project](https://www.chapmantaylor.com/projects/ethos)

## 2. Massing

3D check: refs/ethos/3dtiles/ethos_top.png 2026-12-01

Map survey with `python3 -I tools/massing_parts.py -150,420,10,600 --heights`.
Use the same named ring in `centrum.json` landmarks and buildings. The
vertex mean is near (−68, 487), with rectangular bounds x −93.7 to −27.0
and z 470.1 to 555.0. The long square elevation runs southeast to Mokotowska.
Heights are relative to the lowest grade at the mapped outline.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Ethos at −68, 487 | OSM 20.8 m, 63 corners, 99 × 51 m envelope, 3,583 m². Survey levels 13, 24 and 27 m | Rounded head, long diagonal stone range, covered atrium and lower garden wing | fixed: split the mapped envelope into its visible heights and roof shapes |
| Square stone range and south return | High survey patch around −63, 502, about 27 m | Three office rows at about 3.7 m each above roughly 8 m of retail, with a sloping zinc top. Four rows show on the shorter south return | fixed: keep the stone deck at 25.3 m over the lowest corner and the zinc ridge at 28.4 m |
| Rounded Książęca head | High survey patch around −79, 485, about 27 m | Five office rows at about 3.7 m each above a shop level. The flat beige roof follows the curve and ends at a deep seam by the square range | fixed: retain the curved north nose, flat 25.3 m deck, recess and two banks of plant |
| Short north roof wedge | No separate OSM part | Broad triangular zinc rise joins the low end of the long square roof to the inside of the head | fixed: model the wedge as a sloping feature within the ring |
| Recessed atrium | Interior survey patch near −51, 507, roughly 365 m² at 13 m | A deep court with a blue glass roof well below its surrounding walls. The northwest wall steps outward above it | match: recess the dark blue roof at 13.2 m and step the angled court wall down one level |
| Garden wing | Survey level around −45, 540 at about 24 m | Five glazed office bands at roughly 3.7 m and an exposed base on the falling garden side. A lower flat roof has olive, russet and charcoal fields | fixed: set the long deck at 22.5 m and place the three fields south to north |
| Recessed garden turn | Inside the step of the named outline near −44, 490 | Rose-grey return between the pale head and the dark garden wing. The palace roof sits in front of it | fixed: keep the return recessed under the garden roof line and give the shell its own rose-grey colour |
| Square roof plant | Included in the 27 m group | Two big equipment groups, at the ends of the court edge, with silver ducts farther along | fixed: use a few connected grey enclosures and duct blocks |
| part at −3, 524 | h 27.4 m (LoD2), 28 corners, 38 x 20 m, 540 m2 | Separate curved office with a pale flat roof | not ours: landscaped gap east of the garden wing |
| part at −108, 437 | h 24.1 m (LoD2), 25 corners, 32 x 25 m, 418 m2 | Older corner range across Książęca | not ours: north of the street |
| part at −83, 434 | h 24.1 m (LoD2), 37 corners, 32 x 30 m, 572 m2 | Modern dark glazed offices across Książęca | not ours: north of the street |
| part at −111, 541 (dome) | h 17.5 m (LoD2), 25 corners, 19 x 19 m, 270 m2 | Church dome over the rotunda | not ours: St Alexander’s Church |
| part at −19, 473 | h 17.5 m (LoD2), 25 corners, 35 x 16 m, 420 m2 | Pink palace with articulated roof | not ours: separate palace on Książęca |
| part at −10, 589 | h 14.2 m (LoD2), 15 corners, 14 x 29 m, 386 m2 | Pitched roof beyond the south end | not ours: independent house |
| part at −108, 554 | h 10.9 m (OSM tag only), 13 corners, 13 x 9 m, 93 m2 | South portico mass | not ours: St Alexander’s Church |
| part at −111, 541 (drum) | h 10.9 m (LoD2), 39 corners, 22 x 22 m, 391 m2 | Round church drum below the green dome | not ours: St Alexander’s Church |
| part at −114, 528 | h 10.9 m (OSM tag only), 20 corners, 13 x 9 m, 92 m2 | North portico mass | not ours: St Alexander’s Church |
| part at −19, 568 | h 10.9 m (LoD2), 7 corners, 13 x 11 m, 125 m2 | Low pitched side roof | not ours: southern yard |
| part at −43, 566 | h 10.9 m (LoD2), 10 corners, 29 x 13 m, 200 m2 | Pale pitched roof by the south return | not ours: separate low house |
| part at −101, 557 | h 7.6 m (OSM tag only), 22 corners, 1 x 1 m, 1 m2 | One portico column | not ours: St Alexander’s Church |
| part at −102, 554 | h 7.6 m (OSM tag only), 22 corners, 1 x 1 m, 1 m2 | One portico column | not ours: St Alexander’s Church |
| part at −103, 557 | h 7.6 m (OSM tag only), 22 corners, 1 x 1 m, 1 m2 | One portico column | not ours: St Alexander’s Church |
| part at −106, 558 | h 7.6 m (OSM tag only), 22 corners, 1 x 1 m, 1 m2 | One portico column | not ours: St Alexander’s Church |
| part at −108, 552 | h 7.6 m (LoD2), 13 corners, 13 x 4 m, 15 m2 | South portico roof | not ours: St Alexander’s Church |
| part at −108, 558 | h 7.6 m (OSM tag only), 22 corners, 1 x 1 m, 1 m2 | One portico column | not ours: St Alexander’s Church |
| part at −109, 523 | h 7.6 m (OSM tag only), 22 corners, 1 x 1 m, 1 m2 | One portico column | not ours: St Alexander’s Church |
| part at −110, 559 | h 7.6 m (OSM tag only), 22 corners, 1 x 1 m, 1 m2 | One portico column | not ours: St Alexander’s Church |
| part at −111, 524 | h 7.6 m (OSM tag only), 22 corners, 1 x 1 m, 1 m2 | One portico column | not ours: St Alexander’s Church |
| part at −113, 557 | h 7.6 m (OSM tag only), 22 corners, 1 x 1 m, 1 m2 | One portico column | not ours: St Alexander’s Church |
| part at −113, 559 | h 7.6 m (OSM tag only), 22 corners, 1 x 1 m, 1 m2 | One portico column | not ours: St Alexander’s Church |
| part at −114, 525 | h 7.6 m (OSM tag only), 22 corners, 1 x 1 m, 1 m2 | One portico column | not ours: St Alexander’s Church |
| part at −114, 529 | h 7.6 m (OSM tag only), 18 corners, 13 x 6 m, 55 m2 | North portico roof | not ours: St Alexander’s Church |
| part at −116, 525 | h 7.6 m (OSM tag only), 22 corners, 1 x 1 m, 1 m2 | One portico column | not ours: St Alexander’s Church |
| part at −118, 526 | h 7.6 m (OSM tag only), 22 corners, 1 x 1 m, 1 m2 | One portico column | not ours: St Alexander’s Church |
| part at −121, 526 | h 7.6 m (OSM tag only), 22 corners, 1 x 1 m, 1 m2 | One portico column | not ours: St Alexander’s Church |
| part at −31, 566 | h 7.6 m (LoD2), 10 corners, 22 x 4 m, 77 m2 | Narrow service roof | not ours: southern yard |
| part at −39, 572 | h 7.6 m (LoD2), 7 corners, 28 x 11 m, 209 m2 | Low red-brown pitched range | not ours: independent south range |
| part at −33, 481 | h 4.3 m (OSM tag only), 13 corners, 12 x 5 m, 55 m2 | Low attached palace-side roof | not ours: palace service fabric |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| west | square | 270 | refs/plac3krzyzy/streetview/CAoSFkNJSE0wb2dLRUlDQWdJRHE0X3o1WHc._h090.jpg | yes | long retail podium beneath rows of pale punched stone |
| north | Książęca | 180 | refs/plac3krzyzy/streetview/CAoSFkNJSE0wb2dLRUlDQWdJRDRnTVBMUUE._h000.jpg | no | step between the taller stone mass and lower glazing |
| south | Institute side | 0 | refs/plac3krzyzy/streetview/cQGkjxuzvCGUJ95CBZmtig_h000.jpg | no | low return into the square and adjoining independent building |
| east | garden and court | 90 | none (court and garden obscured from the square) | no | setbacks and ribbons in the massing orbits |


Street photos include Hamilton's views of the Książęca head and the square
and a Mapillary sunset panorama. See `refs/ethos/photos/SOURCES.md`. From the
square, read three straight office rows above the tall glass base. Put the
cross-corner seam between the square range and the rounded Książęca head.
From the north, the base resolves into stone piers and tall glass panels.
The garden elevation uses charcoal ribbons with deeper grey floor bands.

| Face | Rhythm and vertical order |
| --- | --- |
| Square diagonal | Three office rows in a `kit_rhythm` of `[-0.65, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -0.65]`. The 18 tall shop modules below include a retail mezzanine. The upper glass rises to 10.7 m above the model datum as the square stands above the garden grade |
| Książęca | Rounded head in `[-0.62, 1]` then four runs of `[1, 1]`. Straight return `[1, 1, 1, 1, 1, -0.26, 1, 1, 1, 1, 1, 1]`. Five punched rows above tall glass panels and piers. Short east shoulder `[1, 1, -1.7, 1, 1]` |
| South end | Four rows of `[1, 1, 1, -0.35, 1, 1, 1]`. The adjoining lower garden wing reads as five dark glass bays |
| East and atrium | Five glazed garden bands in 17 modules, with a shorter return and glass bays on the inner south, north and west walls |

## 4. Roof

Read `refs/ethos/3dtiles/ethos_top.png`. The square-side zinc light runs
about 67 m. Its pale outer slope sits in front of the west parapet's inner
plant zone, with a shorter angled light toward the rounded head. Groups of
grey ducts sit at both ends of the high roof. The atrium is a recessed blue
glazed trapezoid with fine glazing bars. The garden roof has a long olive
green field and smaller russet and charcoal pads.

## 5. Colour and material

Pale warm limestone wall `#d6c6a9` (M_STONE), graphite accent at the base
`#41474a`, blue-black aluminium frames `#242e38`, with cooler blue-grey
office glass. Zinc is silver-grey `#9ba9b0`. The atrium glass is deep blue,
and the garden mat is muted olive `#626949`. Use the shared material.

## 6. Ground

The glazed base meets paving along the square. Use a slim metal canopy
at the glazed entrance and keep the narrow pavement clear. Use oriented
box sections on solid wall runs. The canopy and recessed roof lights
need no collision boxes.

## 7. Night and hours

Night check: no night photo (the architect and showroom hosts block direct downloads), family default

Family: office tower, screens and shop glass

Profile: `public_dark`

At dusk, the square elevation reads as a tall retail floor with blue sky
in the upper windows. The shop and lowest garden panes switch in groups
through the evening. The upper office rows stay dark under `public_dark`
and the lobby and two separated lower display runs keep a warm glow. The mezzanine and side returns are quieter.

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | Glazed square-front entrance, lower showroom display runs and Książęca entry | Warm white | all night | kit_lobby and kit_curtain display bays |

By day and in rain: evening light warms the square stone and the base takes on the sky's cool tint. Warm shop glass catches on wet paving along the square.

## 8. Detail level and budget

L2 triangle budget 3000. Phase 2 pre-build estimate 2950. Use one site mesh with
shared material codes. Use six-triangle casements (Bars.NONE, no sill)
and keep the long rear office band and court lean. The base allowance
covers the shell, roof forms, plant and lobby pockets.

```sh
python3 -I tools/facade_budget.py casement:227 ribbon:5:17 ribbon:5:5 curtain:3:55 curtain:8:19 shade:10 lesenes:1:7 canopy:2 --base=610 --budget=3000
```

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| podium | Stepped prism with straight and curved edges | To 13.2 m, with a continuous 8.4 m square base at the seam | Named outline | M_STONE, graphite and limestone | Tall glazed retail base |
| head and west range | U-shaped prism | To 25.3 m | Square and Książęca side, around the atrium | M_STONE, limestone | Long diagonal range and curved head |
| garden | Lower prism and inset coloured decks | To 22.5 m | East edge | M_STONE and M_PANE | Green roof and dark glass wing |
| skylights | Sloped zinc light and atrium glass | 67 × 6 m west light, recessed central glass | West parapet and courtyard | M_STONE zinc and deep blue glass | Roof silhouette |
| elevations | kit_rhythm, kit_casements, kit_ribbon, kit_curtain, kit_lesenes, kit_shade | Three to five rows of glazing | Street fronts and atrium | M_PANE and dark frames | Stone grid and reflective base |
| entries | kit_canopy and kit_lobby | Tall street glazing | Square frontage | M_STONE and M_PAVILION | Lit entry |
