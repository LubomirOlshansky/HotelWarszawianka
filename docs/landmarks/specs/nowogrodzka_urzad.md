# Former Bank Rolny at Nowogrodzka 50/54

The north side of Nowogrodzka, game centre `(-1134, 671)`. The stone portico faces south and the street approach in `refs/a_n1517/street/map_771505033568627.jpg` shows its rusticated piers and arched doors. Site `nowogrodzka_urzad` replaces building 1517 and `blk_118252374`.

## Identity

- Two long green hipped ranges with small pointed dormers.
- A projecting pedimented portico with three arched entries and deep cornices.
- A pale stone grid with short attic windows above the main floors.

## Massing

3D check: refs/aleje_nowogrodzka/3dtiles/aleje_nowogrodzka_top.png 2026-12-26

| Volume | Map | 3D view | Verdict |
| --- | --- | --- | --- |
| Main east-west range | 1517, 80 × 28 m bounding box, tagged 20.8 m | Label 1517 in frame f sits on the long green main range; frame b shows both hips | Fixed with a 22.1 m eave and ridges at about 29.5 m |
| South projection | 15 m-wide centre projection with short end returns | Frame b shows the portico toward the street below the green roofs | Fixed with a three-arch entrance and a pediment over the projecting centre |
| Rear stair range | 15 m-wide projection on the opposite side | Frame d shows a pale raised centre set against the lit green roofs | Fixed with a raised range of pale stone under a smaller green hip |
| North neighbours | Separate footprints 1519 and 8025 | Frame f identifies the adjoining return as 1519; the top view shows the party seams | Not ours, neighbouring street-front models cover their own plots |

## Facade

| Side | Faces | View | Photo | Hero | Shows |
| --- | --- | --- | --- | --- | --- |
| South | Nowogrodzka | 180 | refs/a_n1517/street/map_771505033568627.jpg, refs/a_n1517/street/map_1190546811430660.jpg | yes | Rusticated piers carry a deep entablature above the three arch bays and tall gridded glazing |
| North | Internal rear range and party joins | 0 | none (the north side sits behind the buildings on Aleje Jerozolimskie) | no | Frame d shows regularly spaced windows below green dormers, with a pale raised centre |
| East | East end and party join | 90 | none (the street photos show the return only beyond the main facade) | no | Narrow projecting stone return and a short hip, separate from 1519 |
| West | West end and party join | 270 | none (the west join sits behind the neighbouring housing) | no | Narrow rusticated end pavilion against the west party join |

The long front follows seven bays, three arch bays, seven bays, with two windows per end pavilion. `kit_rhythm` retains this count through three tall floors and the short attic row. Three windows above the arches span the height of the entrance projection.

## Roof

Muted green sheet metal with two long hips, smaller hipped ends and a raised central rear wing. Small pointed dormers sit on both long pitches. A few masonry stacks break the ridge.

## Colour

Pale stone `#c8b998`, deeper rustication `#a49578`, ivory frames `#dddcd0`, and green sheet roofs `#79816a`. The stone values come from the street views.

## Ground

The plinth follows the surveyed building outline. The projected middle and two short ends touch the pavement. The perimeter carries car collision.

## Night and hours

Night check: no night photo (the supplied photographs of the bank front are daylight views).
Family: office tower
Profile: office_rows

| Element | Where | Colour | Hours | Kit call |
| --- | --- | --- | --- | --- |
| Lobby | Centre arch under the portico | Muted amber | Dusk to dawn | `kit_night_pane` |
| Stairwells | Glazed raised rear range | Office white | Sparse after hours | `kit_casements` under `office_rows` |

By day and in rain: The projecting stone holds shadows under the cornice while the green roof becomes darker against the pale front in wet weather.

## Detail level and budget

L2 with a named exception with a budget of 5,000 triangles for the two long fronts, the pediment and the hipped roof volumes. The site uses the shared building surface.

## Parts table

| Part | Shape | Size | Position | Material | Feature |
| --- | --- | --- | --- | --- | --- |
| Body | Stepped stone shell | 80 m long, 22.1 m eave | Main plot | Pale stone | Long floor and bay rhythm |
| Portico | Three arches with projecting rusticated piers | 15.3 m across | South centre | Stone and office panes | Pediment and deep shadows |
| Main roofs | Hips with pitched dormers | 7.4 m rise | Both wings | Muted green sheet | Recognisable silhouette |
| Stair block | Raised stone range with hip | 13.7 × 11.4 m | North centre | Pale stone and green sheet | Raised centre behind main ranges |
