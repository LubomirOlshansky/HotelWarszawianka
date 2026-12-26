# Roma office at Nowogrodzka 47A

The south side of Nowogrodzka at Emilii Plater, game centre `(-1064, 716)`. The glazed entrance faces north. The shopfront and entrance beside the older theatre are visible in `refs/a_roma/street/map_1170365206746909.jpg`. Site `roma_office` replaces building 750 and `blk_32132419`.

## Identity

- A tall, round-headed blue glass entrance between two broad glazed fields.
- Beige stone pilasters with brown-red bases over a shop strip.
- White setback floors over flat grey roofs, with a long side wing behind the theatre and roof plant above the street.

## Massing

3D check: refs/aleje_nowogrodzka/3dtiles/aleje_nowogrodzka_top.png 2026-12-26

| Volume | Map | 3D view | Verdict |
| --- | --- | --- | --- |
| North street slab | Part of 750, 27.4 m tag, across the north end of a 74 × 54 m bounding box | Frame f and orbit h135 show the wide arch front stepping back twice | Fixed with a 28 m main eave, a 32 m deck and a 34.75 m white penthouse |
| South return | Narrow leg of the same footprint | Orbit h045 shows the long grey wing and white room near its far end | Fixed with an L-shaped shell and setback, with the far roof room modelled separately |
| West service wing | Small steps in 750 beside the Roma auditorium | The top view and height survey show a low piece against the long return | Fixed with a 6.1 m service wing |
| Theatre and exchange | 1535 and 1541 to the west, CST to the east | The curved hall and glazed exchange join the view on either side | Match the neighbouring sites and keep their separate models |

## Facade

| Side | Faces | View | Photo | Hero | Shows |
| --- | --- | --- | --- | --- | --- |
| North | Nowogrodzka | 0 | refs/a_roma/street/map_582659129969751.jpg, refs/a_roma/street/map_1170365206746909.jpg | yes | Central semicircle, two wide fields, skinny end lights and a red-brown shop strip |
| East | Exchange yard and the long return | 90 | none (the supplied street views stop north of the return) | no | The top and oblique views show a straight run of pale wall and dark horizontal windows |
| West | Theatre roofs and service yard | 270 | none (the auditorium masks the lower wall from the street) | no | Orbit h045 shows short offsets, bands of punched glazing and the lower wing |
| South | Rear service area | 180 | none (viewed from the orbits beyond the 47A street photos) | no | Narrow stepped end with a roof room and pale return walls |

The north rhythm is narrow / wide / arch / wide / narrow. The stone piers follow the five groups and the ground strip uses `kit_rhythm` for nine openings including the entrance. The long returns use rows of horizontal windows across the identified wall segments.

## Roof

Grey felt on the main deck and white setbacks. A slim rail follows the upper terrace. Six grouped housings above the street and a white service room at the south end mark the skyline.

## Colour

Warm beige stone `#d9d0c0`, red-brown base `#80594e`, blue glass `#354e6b` and steel frames `#56626f` follow the daylight street views. The pale upper floors use `#e6e4dc`.

## Ground

The shell follows the street edge and steps around the theatre. The canopy projects over the main doors. A continuous collision perimeter follows the office and service wing.

## Night and hours

Night check: no night photo (the supplied street and aerial frames show daylight only).
Family: office tower + screens and shop glass
Profile: office_rows

| Element | Where | Colour | Hours | Kit call |
| --- | --- | --- | --- | --- |
| Lobby | North entrance under the arch | Warm glass | Dusk to dawn | `kit_curtain` display cells |
| Screen | Ground shop strip with the brown fascia | Warm interior | Retail hours | `kit_shopfront` with `Use.RETAIL` |
| Stairwells | Narrow end bay by the service yard | Cool white | Dusk to dawn | `kit_stair_strip` |

By day and in rain: Beige pilasters catch light along the street while the recessed blue bays read as a continuous glazed screen in wet weather.

## Detail level and budget

L2 with a named exception with a budget of 5,000 triangles for the large glazed front, roof steps and long return. The site uses the shared building surface.

## Parts table

| Part | Shape | Size | Position | Material | Feature |
| --- | --- | --- | --- | --- | --- |
| Shell | L-shaped prism and terrace slabs | 28 m to eave | Main plot | Stone and grey felt | The deep stepped plan |
| Entry | Round window and stepped glazing | 7.3 m wide to a 24.25 m head | North centre | Stone and office panes | Central glazed arch |
| Shop strip | Framed glass and canopy | 5.8 m to office base | Nowogrodzka | Brown-red stone and lit panes | Active ground floor |
| Crown | Two setbacks with rails and plant | 32 m deck, 35.56 m plant | North roof | White stone and grey metal | Roof profile |
