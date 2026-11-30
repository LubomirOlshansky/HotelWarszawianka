# Ethos, Plac Trzech Krzyży

## 1. Identity

The former Holland Park office building at Plac Trzech Krzyży 10/14
has a rounded stone nose on Książęca, tall dark shop glazing facing the
square, a long slanted zinc roof light, and a glazed court beside a
planted garden wing. The 2017 refurbishment made the square frontage
eight metres high at the retail base. [Chapman Taylor project](https://www.chapmantaylor.com/projects/ethos)

## 2. Massing

3D check: refs/ethos/3dtiles/ethos_top.png 2026-11-30

Map survey with `python3 -I tools/massing_parts.py -150,420,10,600 --heights`.
Use the same named ring in `centrum.json` landmarks and buildings. The
vertex mean is near (−68, 487), with rectangular bounds x −93.7 to −27.0
and z 470.1 to 555.0. The long square elevation runs southeast to Mokotowska.
Heights are relative to the lowest grade at the mapped outline.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Ethos outline | OSM 20.8 m, 63 corners, rotated 99 × 51 m envelope, 3,583 m² | Rounded Książęca end, long diagonal stone range, enclosed atrium and a lower garden-side wing | fixed: simplify the mapped notches while retaining the diagonal, rounded north end and stepped east boundary |
| Square stone range | No separate polygon. High survey patches around −79, 485 and −63, 502 at about 27 m | Three rows of punched windows above a double-height glazed base. A recessed metal light rises above the parapet | fixed: main deck at 25.3 m and slanted roof light to 28.4 m |
| Książęca head and south return | Included in Ethos, high survey group around −79, 485 | Five punched rows and tall glazing on the straighter north face, rounded nose on the square and a shallow split between wings. Short stone-and-glass south return | fixed: curve the north plan and continue the high deck around the ends |
| Atrium | Interior survey patch around −51, 507, roughly 365 m² at 13 m | Deep sheltered court with a dark blue glass bottom and glazed inner elevations | match: place the independent glazed roof at 13.2 m within the court |
| Garden wing | Survey level around −45, 540 at about 24 m, 338 m² in that group | Lower glazed range with broad green, dark grey and russet flat roof fields | fixed: step down to a 22.5 m garden deck with its own visible roof fields |
| North parts at −108, 437 and −83, 434 | 24.1 m LoD2 parts, 418 and 572 m², roof returns near 26–31 m | Tenements and modern glazed offices across Książęca | not ours: other side of Książęca |
| East parts at −19, 473 and −33, 481 | 17.5 m LoD2 and 4.3 m OSM part at the east boundary | Low pink palace and associated small structure against the garden-side return | not ours: adjacent palace fabric |
| Curved building to the east and part at −3, 524 | 27.4 m LoD2 part, 540 m² around the eastern cluster | Separate rounded and faceted office volumes across a landscaped gap | not ours: separate garden buildings |
| St Alexander's at −111, 541 and parts around −121…−101, 523…559 | 17.5 m and 10.9 m LoD2 parts, 10.9 m returns and 7.6 m columns/portico parts | Round church with green dome and two porticoes on the square | not ours: church and its portico parts |
| South parts at −10, 589, −19, 568, −43, 566, −31, 566 and −39, 572 | Separate 7.6–14.2 m LoD2 parts with survey roofs at 9–22 m | Red pitched roofs and low houses beyond the south end | not ours: independent houses and yards |

## 3. Facade

Day street photos are listed in `refs/ethos/photos/SOURCES.md`. From the
square, read three straight office rows above the tall glass base. Put the
cross-corner seam between the square range and the rounded Książęca head.
From the north, the base resolves into stone piers and tall glass panels.
The garden elevation uses charcoal ribbons with deeper grey floor bands.

| Face | Rhythm and vertical order |
| --- | --- |
| Square diagonal | One 29-bay regular run, with blind end margins. Three office rows between 9 and 23 m. Tall shop panes in 18 units over the double-height glass base |
| Książęca | Rounded head in four groups of two narrow bays and a single end bay. The straight return has 11 regular bays. Five punched rows on the north and four bays on the short east shoulder, with tall glass panels and piers at street level |
| South end | One six-bay stone group across four rows. The adjoining lower garden wing has five dark glass bays |
| East and atrium | Five glazed garden bands in 17 modules, with a shorter return and glass bays on the inner south, north and west walls |

## 4. Roof

Read `refs/ethos/3dtiles/ethos_top.png`. The square-side zinc light runs
about 67 m. Its pale outer slope sits in front of the west parapet's inner
plant zone, with a shorter angled light toward the rounded head. Groups of
grey ducts sit at both ends of the high roof. The atrium is a recessed blue
glazed trapezoid with fine glazing bars. The garden roof has a long olive
green field and smaller russet and charcoal pads.

## 5. Colour and material

Pale warm limestone `#d6c6a9` (M_STONE), dark taupe graphite at the base
`#41474a`, blue-black aluminium frames `#242e38`, with cooler blue-grey
office glass. Zinc is silver-grey `#9ba9b0`. The atrium glass is deep blue,
and the garden mat is muted olive `#626949`. Use the shared material.

## 6. Ground

The glazed base meets paving along the square. Use a slim metal canopy
at the glazed entrance and keep the narrow pavement clear. Use oriented
box sections on solid wall runs. The canopy and recessed roof lights
need no collision boxes.

## 7. Night and hours

Night check: refs/ethos/night/ethos_night_1.jpg 2026-11-30

Family: office tower, edge and crown

Profile: `public_dark`

The night panorama shows a mostly dark office grid, with shop lighting
and a warm contour on the square elevation. The ground-floor curtain wall
uses grouped shop pockets beneath the dark upper grid.

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| crown | Thin line on the square range parapet and around the rounded north head | Warm cream | all night | kit_edge_line |
| lobby | Glazed square-front entrance, its warm shop pocket and the Książęca entry | Warm white | all night | kit_lobby |

By day and in rain: evening light warms the square stone and the base takes on the sky's cool tint. Warm shop glass catches on wet paving along the square.

## 8. Detail level and budget

L2 triangle budget 3000. Pre-build estimate 2777. One site mesh using
shared material codes. The estimate includes eight triangles per dressed
mullion window, with the long rear office band and court kept lean.

```sh
python3 -I tools/facade_budget.py casement:206 panes:206 ribbon:5:17 curtain:3:26 shade:24 lesenes:1:18 canopy:2 --base=665 --budget=3000
```

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| podium | Stepped prism with straight and curved edges | To 13.2 m | Named outline | M_STONE, graphite and limestone | Tall glazed retail base |
| head and west range | U-shaped prism | To 25.3 m | Square and Książęca side, around the atrium | M_STONE, limestone | Long diagonal range and curved head |
| garden | Lower prism and inset coloured decks | To 22.5 m | East edge | M_STONE and M_PANE | Green roof and dark glass wing |
| skylights | Sloped zinc light and atrium glass | 67 × 6 m west light, recessed central glass | West parapet and courtyard | M_STONE zinc and deep blue glass | Roof silhouette |
| elevations | kit_rhythm, kit_casements, kit_ribbon, kit_curtain, kit_lesenes, kit_shade | Three to five rows of glazing | Street fronts and atrium | M_PANE and dark frames | Stone grid and reflective base |
| entries | kit_canopy and kit_lobby | Tall street glazing | Square frontage | M_STONE and M_PAVILION | Lit entry |
| crown | kit_edge_line | Slim horizontal runs | Square parapet and north head | M_LAMP | Warm outline at night |
