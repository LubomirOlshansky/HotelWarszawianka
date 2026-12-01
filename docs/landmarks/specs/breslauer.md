# Kamienica Leona Breslauera

## 1. Identity

Górnośląska 22 is a 1904 Art Nouveau tenement. Its three upper rows of
narrow windows, asymmetric balcony groupings, peacock ornaments, and
dark pitched roofs around a square court distinguish it from the pale
corner house to the east. The 3D capture and the street photographs
show the weathered building.
[Warsaw heritage inventory](https://bip.warszawa.pl/documents/d/biuro-stolecznego-konserwatora-zabytkow/aktualny-wykaz-zabytkow-ujetych-w-gminnej-ewidencji-zabytkow-19-12-2024#page=197)

## 2. Massing

Use the named seven-corner outline. Górnośląska is the southeast-facing
28 m edge from (369.7, 1061.0) to (397.3, 1057.2). The court takes up
about 13 × 10 m within the 29 × 31 m envelope. The old street block is
`12966425`. The run shared with Myśliwiecka 11 is dropped at
(431.71, 1089.91).

3D check: refs/breslauer/3dtiles/breslauer_top.png 2026-12-01

Map survey: `python3 -I tools/massing_parts.py 330,1017,417,1075 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Górnośląska street range | Named 863 m² outer ring, h 14.2 m. LoD2 band about 23 m above the old mesh base | The base and three tall upper storeys give about 13 m before the extra base height and cornice. Wide dark roof with a ridge running nearly between the party walls and patches of pale metal | fixed: 17.1 m street eave and a 24 m-long grey ridge at 20.5 m |
| West yard wing | West edge of same outline, LoD2 roof on both sides of the court | Long blank outer party wall and lower inner brick elevation, with narrow dark pitched roof | fixed: keep the exposed wall and pitch down to the open court |
| East yard wing | East edge of same outline | Narrow dark roof with courtyard windows below, tight against the light roof of the corner house | fixed: close the site's own court side and stop at the outline |
| North rear range | North edge of same outline | Short rear cross-range and a lower roof bay beside the high pale party wall behind it | fixed: dark north strip with a lower central roof bay |
| Open courtyard | Missing hole in OSM; roof grid coverage is only 654 m² in its principal band | Open rectangle well north of the street range, with brick inner walls and shadowed floor | fixed: about 13.6 × 10.2 m, open to the sky |
| Street ridge chimney groups | Minor LoD2 roof bands | Pale short stacks break up the dark roof, with smaller pots around the court | fixed: four ridge stacks in the massing |
| North 379, 1020 | h 24.1 m, 313 m², LoD2 26–27 m | Pale high party wall and flat grey roof behind the court | not ours: keep the separate apartment house |
| East 404, 1040 | h 20.8 m, 293 m², LoD2 23–25 m | Pale corner tenement with long bright zinc hip | not ours: keep street block 964367464 and its roof ownership |
| West 337, 1056 | h 14.2 m, 906 m², LoD2 about 21 m | Lower west range along the street, with paired archways alongside the target | not ours: keep street block 964367462 |

## 3. Facade

Górnośląska has nine upper axes and eleven openings per row. The
south orbit and `breslauer_face354.png` show paired apertures on both
ends and single openings between them. Use `kit_rhythm`
`[1.52, 0.82, 1, 1, 1, 1, 1, 0.82, 1.52]`. Ground vents around the
central gate follow `[1.24, 1, 1, 0.8, -1.25, 0.8, 1, 1, 1.24]`.

The dark wooden casements have transoms, shaded reveals, tall surrounds
and hoods on the lower levels, with flatter heads on the top row.
Two open iron balcony groups stand high at the ends. Stagger the other short
iron balconies on the inner axes. Place the paired stylised peacock
reliefs above the outer first-floor groups. Carry the weathered canopy
almost the full frontage in two sections, with thin angled struts over
the small dark basement openings and recessed arched gate.

The west party wall is blind. The four brick court faces have smaller
regular panes. The pale corner building and the lower twin arches
either side of the frontage belong to neighbours.
[Conservation account of the peacock placement](https://tvn24.pl/tvnwarszawa/srodmiescie/warszawa-konserwator-nakazal-wlascicielowi-kamienicy-przy-gornoslaskiej-przeprowadzenie-prac-st6863481)

## 4. Roof

The top reference `breslauer_top.png` shows four dark pitched ranges
around the uncovered court. The broad street roof has several zinc-grey
patches with roughly a dozen individually readable low chimney tops
across the whole ring. Keep four dominant groups on the long street
ridge, bring the north central bay down, and use dark weathered greys
for the roofs.

## 5. Colour and material

Use old grey-cream plaster `#b9b4a8`, faded stone accent `#8f8070`,
and soot-dark timber frames `#524d47`. The inner walls are dusty
brick `#92786d`. The roofs are charcoal grey `#555661`, with pale
weathered zinc repairs. Walls and roof use M_STONE and recessed glazing
uses M_PANE.

## 6. Ground

The street slopes along the narrow pavement. Carry collision down
into the grade around the solid walls. Keep the pavement clear under
the weather canopy and keep the inner courtyard open to the sky.

## 7. Night and hours

Night check: no night photo (a 22:05 Commons file is indexed but the image download was denied), family default

Family: residential grid

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | - | - | - | Use the dark profile for the vacant building. |

By day and in rain: The south frontage takes low sun and casts deep shadows below its balconies. After rain the pavement picks up the existing street lamps and the upper windows stay dark.

## 8. Detail level and budget

L2 triangle budget 1400. The pre-build estimate is 1275, with the roof
patches, peacock details and chimney allowance in the base. Review the
top and orbit pairs, then the day, dusk and night facade closeups after
massing sign-off.

```sh
python3 -I tools/facade_budget.py tenement_window:27 casement:9 panes:76 balcony_run:6 gateway:1 canopy:3 shade:10 --base=335 --budget=1400
```

The phase 2 estimate is 1315 triangles against the signed L2 cap of
1400, with peacock reliefs, canopy struts and the roof in the base
allowance.

```sh
python3 -I tools/facade_budget.py tenement_window:31 casement:10 panes:72 balcony_run:6 gateway:1 canopy:2 shade:8 --base=315 --budget=1400
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| street range | rectangular frontage and pitched roof | 28 m wide, eave 17.1 m | Górnośląska | M_STONE grey-cream plaster and charcoal roof | Broad ridge and weathered zinc |
| rear and side wings | pitched roof ring with a low rear bay | 29 × 31 m outer envelope | north, east and west | M_STONE, grey roof over muted brick | Open light court and blank party wall |
| street windows | kit_tenement_window with HOOD and LINTEL | nine axes and three upper rows | Górnośląska | M_STONE and M_PANE | Peacock reliefs and staggered balconies |
| base | recessed kit_gateway and kit_canopy | one street level | Górnośląska | M_STONE and M_PANE | Narrow shaded pavement edge |
