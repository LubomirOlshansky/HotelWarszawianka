# Apartamenty Pereca

## Identity

Pereca 11, developed by Matexi Polska. A white apartment block with an L plan,
rust-brown balcony panels, dark punched windows and the recessed upper levels.
The largely blank east end contrasts with the articulated Pereca and garden fronts.

## Massing

3D check: refs/pereca/3dtiles/pereca_top.png 2026-11-29

Map window from `tools/massing_parts.py -2043,22,-1952,80 --heights`. The
23-point outline measures roughly 50 × 39 m in game coordinates, or 45 × 29 m
in building axes. Collapse the many collinear points to a six-edge L. The
south-facing inside corner is open, with a low podium roof at its east end.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Apartamenty Pereca at -2004, 50 | h 47.2 m OSM, 23 corners, 45 × 29 m, 1120 m² | Glazed ground floor, ten main residential rows, three upper rows and planted roof | fixed: L shaft to 37.1 m and inset three-level crown to 46.6 m |
| Low terrace at inside corner | No separate part | Low dark service deck within the L notch, open above the podium | fixed: add one ground-level wing and retain the open notch above |
| Part at -1957, 30 | h 4.3 m LoD2, 8 corners, 31 × 14 m, 404 m², roofs at about 5 and 7 m | Low hall toward Atrium 2 | not ours: separate east service building |
| Part at -1989, 67 | h 4.3 m OSM, 4 corners, 10 × 2 m, 19 m² | Narrow upstand at the low dark terrace | fixed: retain as a raised element on the terrace |
| Part at -2033, 45 | h 2.5 m OSM, 4 corners, 2 × 2 m, 4 m² | Small separate street object west of the building | not ours: across the service lane |

The tall estate slab west of the service lane and the long slab to the south
frame the same top view. Both are neighbours beyond the map window.

## Facade

Pereca front has the grouping `[1, 1, 1.25, 1.3, 1, 1, 1.15, 1.25, 1, 1, 1]`,
with stacked balconies in two groups and paired windows between. The garden
front of the long bar uses `[1, 1.15, 1, 1.3, 1, 1, 1.15, 1]`. The western
return has `[1.15, 1, 1, 1.15, 1.2, 1]`, plus a balcony at its outer corner.
The short south wing uses `[1.2, 1, 1, 1.32]`, with a deep line of loggias in
the return toward the notch. Keep the east end largely blank below the upper
three levels. Frames are graphite with mullions on the dressed lower floors.

## Roof

`refs/pereca/3dtiles/pereca_top.png` shows muted brown-green planting bounded
by a pale parapet, two irregular clusters of grey vents and lift plant and a
grey strip along the east end. The south notch continues to the roof.

## Colour and material

Warm white wall `#e6e4df`, warm rust accent `#ab6545`, dark graphite frames
`#343941`, and desaturated blue glazing. Roof planting is brown olive
`#8a7659`, with light concrete kerbs and grey plant.

## Ground

A pale canopy binds glazed street bays on Pereca and wraps the west return.
The garden side of the base is darker, with a secondary residential entrance.
Collide the building and the low filled part of its notch only.

## Night and hours

Night check: no night photo (developer gallery shows daylight and search returned unrelated rental listings), family default
Family: residential grid
Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| aviation | opposing rooftop corners | steady red | all night | M_LAMP |
| stairwells | sheltered inner return beside the garden entrance | pale warm glass | all night | M_PAVILION panes at stair landings |

By day and in rain: low sun warms the white west face and rust balcony
panels. In rain, low shop and entrance windows colour the pavement.

## Detail level and budget

L2. **3000 triangles**. `facade_budget.py panes:232 casement_dressed:62
balcony_run:38 loggia:24 shopfront:6 canopy:2 stair_strip:1:13 shade:18
--base=500 --budget=3000` estimated 2860 triangles before modelling. Shape
turntable first, then day, dusk, night and late closeups and night orbit. One
shared-material mesh.

## Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| main | stepped L prisms | 45 × 29 m, 46.6 m to roof | outline | M_STONE | stepped point block |
| planting | cap, parapet, plant boxes | low HVAC clusters | roof and eastern margin | M_STONE | brown-green crown |
| flats | kit_rhythm, kit_casements, kit_panes | 13 residential floors | street and garden fronts | M_PANE | residential grid |
| balconies | kit_balcony_run and kit_loggia | 1.1 m deep balcony bands | stacked at street and garden sides | M_STONE, M_PANE | rust panels and projecting slabs |
| shop base | kit_shopfront and kit_canopy | 3.4 m glass | Pereca and west return | M_PANE, M_STONE | sheltered retail |
| stairs | lit landing quads | 13 landings | inner return | M_PAVILION | lit stair |
| beacons | lamp boxes | 0.35 m | opposed roof corners | M_LAMP | aviation |
