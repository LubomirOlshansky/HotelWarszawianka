# Wola Center (Wola)

Site key `wola_center` in `game/scripts/landmarks/wola.gd`.
[Kuryłowicz project and elevations](https://www.apaka.com.pl/en/projekty/biurowiec-wola-center).
[Project description and street photographs](https://architektura.muratorplus.pl/prezentacje/realizacje/budynek-biurowy-wola-center-aa-w8Nx-sSkZ-hUTj.html).

## 1. Identity

Four connected office volumes at Przyokopowa 33. Two graphite towers
with vertical fins rise behind the lower wings' stone ribbons. The plaza
recess, twin roof wells and roofed atrium give the complex its shape.

## 2. Massing

Use the 19-point named outline (centrum landmark 821) and the four mapped
component footprints. The local origin is (−3030, 287), with u east along
(44.5, −9.1) and v perpendicular south. The complex has four- and
seven-storey wings and two 12-storey towers. The 3D Tiles show the green
low decks and framed roof wells above both towers. The 2018 map mesh has
no roof levels inside the parcel. Use 16 m and 28 m for the wings, 49.5 m
to the tower parapets and 54.5 m to the taller east crown screen. The
covered atrium spans the gap between the towers, below both tops.

3D check: refs/wola_center/3dtiles/wola_center_top.png 2026-11-28

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| West tower | OSM part 3475 at −3061, 289, h 55 m, 40 × 19 m, 751 m² | Narrow 12-storey block with deeply framed, crowded plant deck | match west tower and inset plant |
| East tower | Duplicate OSM parts 3476 and 3546 at −3012, 284, h 55 m, 39 × 20 m, 780 m² | One parallel tower, with a brighter panel on its rooftop screen | match one tower with raised crown screen |
| South wing | OSM part 3472 at −3035, 309, h 20.8 m, 77 × 44 m, 1260 m² | Taller banded wing with a notched planted deck and plant over the lane | differs: seven storeys and 28 m deck from the obliques |
| North and east wing | OSM part 3473 at −3034, 267, h 10.9 m, 105 × 35 m, 2539 m² | Lower four-storey wrap, with a rectangular roof well off the plaza | differs: 16 m deck with recessed lightwell |
| Atrium and entrance | OSM part 3474 at −3016, 275, h 7.6 m, 21 × 20 m, plus untagged gap between towers | Gridded skylight spans the central gap. Plaza cuts into the east front between the wings | fixed: covered atrium with glazed entry on the east tower line |
| LIXA works and other neighbours | Separate outlines beyond landmark 821. Examples include Crown Square at −2995, 362 and the 30.7 m part at −3047, 217 | Blocks under construction and white and grey office blocks crowd the orbits | not ours: neighbouring blocks across the streets |

## 3. Facade, base to top

Use the 4.6 m glazed foot, then three office rows on the north wing and
six on the south. Use the repeated three-light bands along the lower
Przyokopowa wing, with a wider slot toward the plaza. Use groups of
four to five lights on the long Karolkowa and side-street benches,
with gaps at the pilasters and service recesses.

- Plaza entry: `[-0.6, 1, 1, 1.35, 1, 1, -0.6]`.
- North wing, east-facing end: `[1, 1, 1, -0.25, 1, 1, 1.3]`.
- North street run: `[1, 1, 1, -0.23, 1, 1, 1, -0.23, 1, 1, 1]`
  on each long field. Short notch returns carry a blank or single slot.
- South wing, outer long runs: `[1, 1, 1, 1, -0.28, 1, 1, 1, 1]`.
  The broadest field adds a fifth light to each group.
- Tower ends: eight structural slots per end. Long outer tower walls
  use 15 slots. The court walls use a finer continuous glass field.

Wall graphite blue `#35414c`, aluminium accent `#84939a` and black-grey
frame `#232a31` separate the main materials. Blue-grey vision panes sit
between vertical blades on the towers and horizontal stone on the wings.
The east end of the tall screen carries a muted green panel from the
reference capture. Treat it as a single panel without tenant graphics.

## 4. Roof

Olive planted terraces with grey coping, roof plant and an inset north
lightwell. A shallow gridded glass roof covers the central atrium.
The tower decks have inset dark screens and paired service banks.

## 5. Colour and material

Stone and metal in `M_STONE`, kit glass in `M_PANE` and the atrium
entry in `M_PAVILION`. Match the graphite stone in daylight and use
the grey-blue glass to pick up the courtyard and plaza.

## 6. Ground and night

Sink the base 0.7 m under the minimum ground and use the named outline
for street collision. Group the ribbons by office floor on each face.
Keep the plaza entrance illuminated.

## 7. Detail level and budget

L3, triangle budget 5500. Pre-build allowance from `facade_budget.py`
is 5044 triangles including 700 for massing, roofs and the skylight.

## 8. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| wings | two notched prisms | 16 and 28 m | north/east and south/west | M_STONE / M_PANE | ribbons and planted roofs |
| towers | paired bars | about 39 × 20 m each | west and east of the atrium | M_STONE / M_PANE | vertical slot rhythm and inset crowns |
| atrium | shallow glazed cap over a link | about 28 × 32 m | between towers | M_STONE / M_PANE | skylight grid and recessed plaza lobby |

## 9. Left out

Tenant graphics, raised roof access details and individual glass facets
inside the atrium. Storey heights and intermediate roof levels are
estimated from the map outline and photographs.
