# Przystań Warszafka

## Identity

The beach club north of Most Łazienkowski. Pale sand courts fill the space between the port drive and the river path. Two dark-roofed pavilions, white umbrellas and a round white tent mark the café terrace.

## Massing

3D check: refs/deski_area/3dtiles/deski_area_top.png 2026-12-01

The source manifest dates the capture to 2026-12-03. Survey box (1450, 900) to (1550, 1015). Both pavilions are one storey, ~3.2–3.7 m to the eaves.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| west pavilion (1472, 933) | 6637, 22 × 11 m, 10 m tag | One storey with a long dark-grey shallow gable | fixed: lower to one storey |
| small pavilion (1497, 917) | 6636, 12 × 15 m, 7.6 m tag | Short one-storey cluster with stepped slate roof | fixed: lower and use clipped footprint |
| sand field | twelve mapped pitch polygons | Broad pale bed with eight distinct dark net spans | fixed: continuous sand and eight nets on mapped axes |
| deck | unmapped | L-shaped timber strip along the pavilions and between the courts, dotted with white umbrellas | fixed: add terrace and umbrellas |
| round tent | unmapped | Round white peaked canopy about 7 m across | fixed: add radial canopy at deck end |
| perimeter | unmapped | Low dark edge towards the drive and bridge | fixed: add low boundary with a terrace opening |
| north spit halls | 5444 and 5446, north of survey | Separate blue-grey roofs behind the trees | not ours: north spit lane |
| river boat | unmapped within site | Long white houseboat beyond the riverside path | not ours: separate mooring |

## Facade

Long café pavilion terrace side [1, 2, 2, -1, 1], with dark-framed glazing and a broad shaded eave. Drive side [1, -2, 1, -2, 1], with smaller windows. Smaller pavilion casements take the rhythm [1, -1, 2, 1] around the stepped plan. Groupings are estimated from oblique views of the terrace.

## Roof

The top view shows a long shallow blue-charcoal roof and a smaller stepped slate roof. White radial umbrellas lead to the larger white tent at the deck end.

## Colour and material

Sun-faded ochre timber walls, blue-charcoal roof and fascia accent, nearly black window frames. The deck is warm timber, the sand cream and the tent near-white.

## Ground

A continuous sand bed around the mapped pitches, dark net lines, pale tapes and a low dark perimeter. The deck runs across the pavilions and between the courts. Leave the port drive and riverside path clear.

## Night and hours

Night check: refs/deski_area/night/plaza_przystan_night_1.jpg 2020-12-04
Family: screens and shop glass, neon and letters
Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| letters | west pavilion terrace fascia | warm white | all night | M_LAMP pixel sign |
| lobby | cafe glass facing the terrace | amber | dusk into late evening | kit_lobby with closing schedule |
| edges | low lamps along the terrace and sconces under the river-side eave | warm cream and amber | all night | M_LAMP fixtures and kit_edge_line |

By day and in rain: Low west sun warms the timber and catches the glass. On wet boards the bar and the small lights are the highlights.

## Detail level and budget

L2, 1850 triangles. Plan before build from facade_budget.py shopfront:5 casement_dressed:8 shade:4 --base=1520 (1674 triangles). Review top, eight orbit views and four driving-zoom angles through the night.

## Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| bar | timber pavilion, low gable and kit_casements | ~22 × 11 × 4.5 m | 6637 | ochre and slate | west clubhouse |
| kiosk | stepped pavilion with kit_casements | ~12 × 15 × 4 m | 6636 | ochre and slate | east clubhouse |
| sand | draped field and eight net spans | ~50 × 82 m | mapped cluster | cream | beach volleyball |
| deck | timber platform | ~6 m wide | from pavilions to tent | warm timber | terrace |
| umbrellas | radial white canopies | 2.8 m across | deck | white textile | café |
| tent | radial marquee | ~7 m across | deck end | white textile | round tent |
| boundary | dark rails | ~0.9 m high | court edges | timber | sand enclosure |
