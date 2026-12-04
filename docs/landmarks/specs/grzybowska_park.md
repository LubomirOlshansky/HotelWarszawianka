# Grzybowska Park

## 1. Identity

The office at Grzybowska 5A curves along the street below a thin projecting
roof edge. Its west end is a tall sandstone panel. A square east wing
turns toward the landscaped rear and encloses one side of a service notch.
The glass frontage appears blue-green against the rear's pale vertical
grid. [Building owner](https://grzybowskapark.pl/),
[street photographs](https://fotopolska.eu/Grzybowska_5a_Warszawa)

## 2. Massing

Use the named 22-point outline. Keep its bow along Grzybowska, its small
east return notch and the deeper rear service recess. The upper office
volume stays at a common height across both wings. Its thin roof projects
along the curve and round the northeast corner.

3D check: refs/grzybowska_park/3dtiles/grzybowska_park_top.png 2026-12-01

Map survey: `python3 -I tools/massing_parts.py -1640,-334,-1540,-257 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Grzybowska Park main curve | Named 22-corner shell, 63 × 37 m, 1473 m², tag 27.4 m. LoD2 roof band near 30 m | Ground and seven office levels, about 8 × 3.7 m. Long shallow arc and dark overhanging crown | fixed: flat main roof at 29.6 m with a thin projecting rim |
| Square rear wing | Same outline and roof band | Seven upper rows plus ground on the square stone-grid volume. A deep open slip between the rear faces holds the service drive | match: same 29.6 m roof, open rear notch |
| Lower plinth | Part of the named outline | Street base is pulled in behind the glass body. A deeper recess under the west rear wing fronts the access ramp | fixed: inset 4.2 m ground level, with the roof of the recess under the body |
| Recessed rooftop plant | Within the 30 m LoD2 band | One angular dark plant enclosure follows the bent deck. A long central duct and two rectangular fan banks stand above it | fixed: inset L-shaped enclosure, central duct and paired east banks to roughly 32 m |
| South part −1630, −264 | h 14 m, 909 m²; LoD2 bands at 5 and 9 m | Separate low green-grey roof behind the landscaped strip | not ours: retain the southern low building |
| North and east context | Outside survey; Pasaż Saski and taller residential runs | Cream terraces across Grzybowska, tall panel slabs at both ends | not ours: separate residences and city slabs |

## 3. Facade

From the west stone bookend towards the round northeast turn, the long
glass chords carry modules in `[[4, 5], [3, 5], [6], [5]]` groups.
The four short chords of the rounded turn carry one pane each and the
short glass return has `[2, 3]` groups. The pale east return uses
`[1.2, 1, 1, 1, 1, -0.7, 1, 1]`, with the blind seam at the service joint.
The west stone bookend uses `[-2.8, 1, 1, -0.5]`, leaving its wide
masonry face clear. Use dark mullions and horizontal floor edges on
the curve. The west rear field has 19 panes per row and the square
wing's rear has a 12-unit stone grid, with narrower openings around
the service recess.

The recessed ground floor has seven street shop and lobby modules, shaded by
the main office body and the projecting roof above. Use a stone panel at the
west end and keep the car ramp clear of ground-floor panes.

## 4. Roof

`grzybowska_park_top.png` shows a dark curved metal edge along Grzybowska,
a pale concrete rim round the rear, and a dark setback L around the
mechanical equipment. Model one pale central duct and two grey fan banks
as coarse solid volumes. Leave individual fans and the finer ducts for
Phase 2.

## 5. Colour and material

Wall warm sandstone `#c9beab`, curtain field accent blue-grey `#67808b`,
frames charcoal `#41494c`. The main deck is warm concrete `#a79f94`,
street rim muted charcoal `#545c60`, plant deck slate grey `#6b6d70`.
Use M_STONE for these opaque shapes, M_PANE for the curtain windows and
M_PAVILION at the lobby.

## 6. Ground

Keep the front retail paving and the trees by the rounded east corner open.
The west rear service lane enters the notch at the foot of the stone end
wall. Car collision follows the inset base, clear of the pavement and the
open part of the service approach.

## 7. Night and hours

Night check: no night photo (the captioned Builder night image was inaccessible; the 2016 Fotopolska frame resolves the lit roof edge before dark), family default

Family: office tower, edge and crown

Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| crown | underside of the bowed street roof edge around the northeast corner | warm gold | all night | kit_edge_line in M_LAMP |
| lobby | main recessed street entry | warm white | all night | kit_lobby |

By day and in rain: Low sun catches the west sandstone and the curved glass mirrors the sky. The wet sidewalk reflects the lobby below and the warm tracing around the roof edge. [Lighting article and image caption](https://builderpolska.pl/wp-content/uploads/2015/12/Ar_06_2023-mprasa.pdf#page=14)

## 8. Detail level and budget

L2 triangle budget 2800 from the 2489-triangle pre-build estimate, including
the projecting roof, plant and lighting allowance. Check the top pair and
orbit first. The facade sheet and its lit roof edge belong to Phase 2.

```sh
python3 -I tools/facade_budget.py curtain:8:34 casement:174 panes:148 shopfront:7 shade:22 --base=475 --budget=2800
```

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| base | inset concave prism | 4.2 m top | below the office body | M_STONE dark grey | Sheltered ground floor and ramp approach |
| office body | curved and stepped prism with square return | 29.6 m top | Grzybowska and south wing | M_STONE sandstone and blue-grey | Glass curve and square rear wing |
| roof rim | shallow projecting roof plate | about 1.3 m outward at the street | north curve and east turn | M_STONE and muted charcoal | Continuous dark roof edge |
| plant | inset angular enclosure, duct and fan banks | about 32 m tops | central roof and east rear wing | M_STONE grey membrane | Roof machinery behind the pale rim |
| windows | kit_curtain, kit_casements and kit_panes | seven rows over the shop floor | curve, end returns and rear grid | M_PANE | Two different elevations around one roof |
| entry | kit_shopfront and kit_lobby | seven modules | recessed base | M_PAVILION and M_STONE | Ground-floor shop and lobby shadow |
| crown light | kit_edge_line | follows the street curve | underside of roof edge | M_LAMP warm gold | Night silhouette |
